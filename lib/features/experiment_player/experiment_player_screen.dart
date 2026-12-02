import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_svg/flutter_svg.dart';
import 'package:go_router/go_router.dart';

import '../../core/audio/audio_controller.dart';
import '../../core/settings/app_settings.dart';
import '../../core/theme/app_theme.dart';
import '../../engine/sense_engine.dart';
import '../../l10n/app_localizations.dart';
import '../app_state/app_providers.dart';
import 'primitive_painter.dart';

class ExperimentPlayerScreen extends ConsumerStatefulWidget {
  final PuzzleItem puzzle;
  final String entryPath;
  final String mode;
  final String? canonicalSignature;
  final String? templateId;

  const ExperimentPlayerScreen({
    super.key,
    required this.puzzle,
    required this.entryPath,
    required this.mode,
    this.canonicalSignature,
    this.templateId,
  });

  @override
  ConsumerState<ExperimentPlayerScreen> createState() =>
      _ExperimentPlayerScreenState();
}

class _ExperimentPlayerScreenState
    extends ConsumerState<ExperimentPlayerScreen> {
  late ExperimentSessionState _session;
  final List<String> _selectedIds = [];
  String? _pendingDoubleTapId;
  bool _hintVisible = false;
  String? _feedbackBanner;
  bool _isCorrectFeedback = false;
  late final DateTime _startedAt;

  @override
  void initState() {
    super.initState();
    _session = ExperimentSessionState(puzzleId: widget.puzzle.id);
    _startedAt = DateTime.now();
  }

  Future<void> _onOptionTap(String optionId) async {
    if (_session.status != ExperimentStatus.active) return;

    final audio = ref.read(audioControllerProvider);
    final engine = ref.read(senseEngineProvider);
    final interaction = widget.puzzle.interaction;

    if (interaction == InteractionType.singleTap) {
      await _evaluateSelection(engine, [optionId]);
      return;
    }

    if (interaction == InteractionType.doubleTap) {
      if (_pendingDoubleTapId == optionId) {
        await _evaluateSelection(engine, [optionId], doubleTapConfirmed: true);
      } else {
        await audio.playSfx('sfx_select_first.wav');
        setState(() {
          _pendingDoubleTapId = optionId;
          _feedbackBanner = null;
        });
      }
      return;
    }

    // sequential_pair
    if (_selectedIds.contains(optionId)) {
      await audio.playSfx('sfx_deselect.wav');
      setState(() => _selectedIds.remove(optionId));
      return;
    }
    _selectedIds.add(optionId);
    if (_selectedIds.length < 2) {
      await audio.playSfx('sfx_select_first.wav');
      setState(() {});
    } else {
      final pair = List<String>.from(_selectedIds);
      _selectedIds.clear();
      await _evaluateSelection(engine, pair);
    }
  }

  Future<void> _evaluateSelection(
    SenseEngine engine,
    List<String> selected, {
    bool doubleTapConfirmed = false,
  }) async {
    final audio = ref.read(audioControllerProvider);
    final settings = ref.read(appSettingsProvider);
    final res = engine.puzzleValidator.validateAnswer(
      puzzle: widget.puzzle,
      selectedOptionIds: selected,
      isDoubleTapConfirmed: doubleTapConfirmed,
    );

    if (res.isCorrect) {
      if (settings.hapticsEnabled) HapticFeedback.mediumImpact();
      await audio.playSfx('sfx_correct.wav', duckBgm: true);
      setState(() {
        _session = _session.markSolved();
        _pendingDoubleTapId = null;
        _isCorrectFeedback = true;
        _feedbackBanner = settings.localeCode == 'id' ? 'Tepat!' : 'Solved!';
      });
      await _persistOutcome(isSolved: true, revealed: false);
      if (mounted) _showExplanationSheet(wasSolved: true);
    } else {
      if (settings.hapticsEnabled) HapticFeedback.heavyImpact();
      await audio.playSfx('sfx_wrong.wav');
      setState(() {
        _session = _session.recordWrongAttempt();
        _pendingDoubleTapId = null;
        _isCorrectFeedback = false;
        _feedbackBanner = settings.localeCode == 'id'
            ? 'Belum tepat. Amati kembali aturannya.'
            : 'Not quite. Observe the pattern again.';
      });
    }
  }

  Future<void> _persistOutcome({
    required bool isSolved,
    required bool revealed,
  }) async {
    final db = ref.read(databaseProvider);
    final now = DateTime.now().millisecondsSinceEpoch;
    final elapsed = DateTime.now().difference(_startedAt).inMilliseconds;
    final codexNum = int.tryParse(widget.puzzle.codexId.split('_').last) ?? 1;

    if (widget.canonicalSignature != null) {
      await db.commitProceduralOutcome(
        profileId: 'local_default',
        signature: widget.canonicalSignature!,
        templateId: widget.templateId ?? 'procedural',
        tier: widget.puzzle.tier.index + 1,
        assisted: _hintVisible || revealed,
        dateUtc: DateTime.now().toUtc().toIso8601String().substring(0, 10),
        requestedInsight: isSolved && !revealed ? 10 : 0,
        idempotencyKey: 'proc_${widget.canonicalSignature}_$now',
        nowEpochMs: now,
      );
    } else {
      await db.commitStoryResolution(
        profileId: 'local_default',
        attemptId: 'att_${widget.puzzle.id}_$now',
        puzzleId: widget.puzzle.id,
        act: widget.puzzle.act,
        codex: codexNum,
        entryPath: widget.entryPath,
        mode: widget.mode,
        result: isSolved
            ? (_hintVisible ? 'assisted' : 'independent')
            : 'unresolved',
        isSolved: isSolved,
        wrongCount: _session.wrongAttempts,
        hintsUsed: _hintVisible ? 1 : 0,
        revealed: revealed,
        activeDurationMs: elapsed,
        idempotencyKey: 'story_${widget.puzzle.id}',
        insightDelta: isSolved && !revealed ? 15 : 0,
        xpEventId: 'xp_${widget.puzzle.id}',
        xpDelta: isSolved && !revealed ? 25 : 0,
        nowEpochMs: now,
      );
    }

    await db.recordSelectionEpisode(
      episodeId: 'ep_${widget.puzzle.id}_$now',
      puzzleId: widget.puzzle.id,
      codexId: widget.puzzle.codexId,
      category: widget.puzzle.primitive.name,
      mechanic: widget.puzzle.interaction.name,
      templateId: widget.templateId ?? widget.puzzle.id,
      tier: widget.puzzle.tier.index + 1,
      outcome: isSolved ? 'solved' : 'skipped',
      closedAt: now,
    );
  }

  void _showExplanationSheet({required bool wasSolved}) {
    final settings = ref.read(appSettingsProvider);
    final p = DvsPalette.of(settings.themeMode);
    showModalBottomSheet<void>(
      context: context,
      isDismissible: false,
      backgroundColor: p.bgSurface,
      builder: (ctx) => Padding(
        padding: const EdgeInsets.all(24),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                SvgPicture.asset(
                  'assets/ui/ui_check.svg',
                  width: 24,
                  height: 24,
                  colorFilter: ColorFilter.mode(
                    p.stateCorrect,
                    BlendMode.srcIn,
                  ),
                ),
                const SizedBox(width: 10),
                Text(
                  wasSolved
                      ? (settings.localeCode == 'id'
                            ? 'Penemuan Berhasil'
                            : 'Discovery Complete')
                      : (settings.localeCode == 'id'
                            ? 'Solusi Ditampilkan'
                            : 'Solution Revealed'),
                  style: Theme.of(context).textTheme.titleLarge,
                ),
              ],
            ),
            const SizedBox(height: 12),
            Text(
              widget.puzzle.explanation.resolve(settings.localeCode),
              style: Theme.of(context).textTheme.bodyLarge,
            ),
            const SizedBox(height: 20),
            SizedBox(
              width: double.infinity,
              height: 48,
              child: FilledButton(
                style: FilledButton.styleFrom(backgroundColor: p.accentPrimary),
                onPressed: () {
                  Navigator.of(ctx).pop();
                  context.pop();
                },
                child: Text(
                  settings.localeCode == 'id' ? 'Lanjutkan' : 'Continue',
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final settings = ref.watch(appSettingsProvider);
    final p = DvsPalette.of(settings.themeMode);
    final l10n = AppLocalizations.of(context)!;

    return Scaffold(
      appBar: AppBar(
        backgroundColor: p.bgCanvas,
        foregroundColor: p.inkPrimary,
        elevation: 0,
        title: Text(
          '${widget.puzzle.primitive.name.toUpperCase()} · ${widget.puzzle.tier.name.toUpperCase()}',
          style: const TextStyle(fontFamily: 'JetBrainsMono', fontSize: 14),
        ),
      ),
      body: ParchmentBackdrop(
        mode: settings.themeMode,
        child: SafeArea(
          child: Padding(
            padding: const EdgeInsets.all(20),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Text(
                  widget.puzzle.prompt.resolve(settings.localeCode),
                  style: Theme.of(context).textTheme.titleLarge,
                ),
                const SizedBox(height: 14),
                Semantics(
                  label:
                      'Puzzle visual canvas for ${widget.puzzle.primitive.name}',
                  child: SizedBox(
                    height: 170,
                    child: RepaintBoundary(
                      child: CustomPaint(
                        painter: PrimitiveCanvasPainter(
                          puzzle: widget.puzzle,
                          palette: p,
                        ),
                      ),
                    ),
                  ),
                ),
                const SizedBox(height: 12),
                if (_hintVisible)
                  Card(
                    child: Padding(
                      padding: const EdgeInsets.all(12),
                      child: Text(
                        widget.puzzle.hint.resolve(settings.localeCode),
                        style: Theme.of(context).textTheme.bodyMedium,
                      ),
                    ),
                  ),
                if (_feedbackBanner != null)
                  Padding(
                    padding: const EdgeInsets.only(top: 6),
                    child: Text(
                      _feedbackBanner!,
                      style: TextStyle(
                        color: _isCorrectFeedback
                            ? p.stateCorrect
                            : p.stateWrong,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                  ),
                const SizedBox(height: 12),
                Expanded(
                  child: ListView.separated(
                    itemCount: widget.puzzle.options.length,
                    separatorBuilder: (_, _) => const SizedBox(height: 10),
                    itemBuilder: (context, idx) {
                      final opt = widget.puzzle.options[idx];
                      final isPending =
                          _pendingDoubleTapId == opt.optionId ||
                          _selectedIds.contains(opt.optionId);
                      return Semantics(
                        button: true,
                        label: opt.label.resolve(settings.localeCode),
                        child: ConstrainedBox(
                          constraints: const BoxConstraints(minHeight: 54),
                          child: OutlinedButton(
                            style: OutlinedButton.styleFrom(
                              backgroundColor: isPending
                                  ? p.accentSecondary.withValues(alpha: 0.16)
                                  : p.bgSurface,
                              side: BorderSide(
                                color: isPending
                                    ? p.accentSecondary
                                    : p.borderHairline,
                                width: isPending ? 2.0 : 1.2,
                              ),
                              shape: RoundedRectangleBorder(
                                borderRadius: BorderRadius.circular(12),
                              ),
                            ),
                            onPressed: () => _onOptionTap(opt.optionId),
                            child: Text(
                              opt.label.resolve(settings.localeCode),
                              style: Theme.of(context).textTheme.bodyLarge,
                            ),
                          ),
                        ),
                      );
                    },
                  ),
                ),
                Row(
                  children: [
                    if (_session.freeHintUnlocked && !_hintVisible)
                      Expanded(
                        child: OutlinedButton.icon(
                          onPressed: () {
                            ref
                                .read(audioControllerProvider)
                                .playSfx('sfx_hint_reveal.wav');
                            setState(() => _hintVisible = true);
                          },
                          icon: SvgPicture.asset(
                            'assets/ui/ui_hint.svg',
                            width: 18,
                            height: 18,
                          ),
                          label: Text(l10n.freeHint),
                        ),
                      ),
                    if (_session.emergencySkipUnlocked) ...[
                      const SizedBox(width: 10),
                      Expanded(
                        child: OutlinedButton.icon(
                          onPressed: () async {
                            setState(() => _session = _session.markSkipped());
                            await _persistOutcome(
                              isSolved: false,
                              revealed: true,
                            );
                            if (mounted) {
                              _showExplanationSheet(wasSolved: false);
                            }
                          },
                          icon: SvgPicture.asset(
                            'assets/ui/ui_skip.svg',
                            width: 18,
                            height: 18,
                          ),
                          label: Text(l10n.emergencySkip),
                        ),
                      ),
                    ],
                  ],
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
