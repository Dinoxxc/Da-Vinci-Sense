import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_svg/flutter_svg.dart';
import 'package:go_router/go_router.dart';

import '../../core/audio/audio_controller.dart';
import '../../core/settings/app_settings.dart';
import '../../core/theme/app_theme.dart';
import '../../core/widgets/florentine_widgets.dart';
import '../../engine/sense_engine.dart';
import '../../l10n/app_localizations.dart';
import '../app_state/app_providers.dart';
import '../app_state/session_coordinator.dart';
import 'primitive_painter.dart';

class ExperimentPlayerScreen extends ConsumerStatefulWidget {
  final PlaySessionKind sessionKind;
  final ActiveExperimentPayload initialPayload;

  const ExperimentPlayerScreen({
    super.key,
    required this.sessionKind,
    required this.initialPayload,
  });

  @override
  ConsumerState<ExperimentPlayerScreen> createState() =>
      _ExperimentPlayerScreenState();
}

class _ExperimentPlayerScreenState
    extends ConsumerState<ExperimentPlayerScreen> {
  late ActiveExperimentPayload _payload;
  late ExperimentSessionState _session;
  final List<String> _selectedIds = [];
  String? _pendingDoubleTapId;
  bool _hintVisible = false;
  String? _feedbackBanner;
  bool _isCorrectFeedback = false;
  late DateTime _startedAt;
  int _sessionStreak = 0;
  int _episodeCounter = 1;

  @override
  void initState() {
    super.initState();
    _payload = widget.initialPayload;
    _resetForPayload(_payload);
  }

  void _resetForPayload(ActiveExperimentPayload next) {
    _payload = next;
    _session = ExperimentSessionState(puzzleId: next.puzzle.id);
    _selectedIds.clear();
    _pendingDoubleTapId = null;
    _hintVisible = false;
    _feedbackBanner = null;
    _isCorrectFeedback = false;
    _startedAt = DateTime.now();
  }

  Future<void> _loadNextExperiment() async {
    final cachedRepo = ref.read(packRepositoryProvider).value;
    final repo =
        (cachedRepo == null && widget.sessionKind == PlaySessionKind.quickPlay)
        ? await ref.read(packRepositoryProvider.future)
        : cachedRepo;
    final loader = SessionPuzzleLoader(
      engine: ref.read(senseEngineProvider),
      db: ref.read(databaseProvider),
      repo: repo,
    );
    _episodeCounter++;

    late ActiveExperimentPayload next;
    switch (widget.sessionKind) {
      case PlaySessionKind.chronicle:
        final currentSlot = _payload.codexSlot ?? 1;
        final nextSlot = currentSlot >= 50 ? 1 : currentSlot + 1;
        next = loader.loadChronicleSlot(
          codexId: _payload.codexId ?? 'codex_01',
          slotIndex: nextSlot,
        );
        break;
      case PlaySessionKind.quickPlay:
        next = await loader.loadNextQuickPlay(episodeCounter: _episodeCounter);
        break;
      case PlaySessionKind.infinitum:
        next = loader.loadNextInfinitum(
          mode: _payload.mode,
          episodeCounter: _episodeCounter,
          tier: _payload.puzzle.tier,
        );
        break;
    }

    unawaited(ref.read(audioControllerProvider).playSfx('sfx_page_turn.wav'));
    if (mounted) {
      setState(() => _resetForPayload(next));
    }
  }

  Future<void> _onOptionTap(String optionId) async {
    if (_session.status != ExperimentStatus.active) return;

    final audio = ref.read(audioControllerProvider);
    final engine = ref.read(senseEngineProvider);
    final interaction = _payload.puzzle.interaction;

    if (interaction == InteractionType.singleTap) {
      await _evaluateSelection(engine, [optionId]);
      return;
    }

    if (interaction == InteractionType.doubleTap) {
      if (_pendingDoubleTapId == optionId) {
        await _evaluateSelection(engine, [optionId], doubleTapConfirmed: true);
      } else {
        unawaited(audio.playSfx('sfx_select_first.wav'));
        setState(() {
          _pendingDoubleTapId = optionId;
          _feedbackBanner = null;
        });
      }
      return;
    }

    if (_selectedIds.contains(optionId)) {
      unawaited(audio.playSfx('sfx_deselect.wav'));
      setState(() => _selectedIds.remove(optionId));
      return;
    }
    _selectedIds.add(optionId);
    if (_selectedIds.length < 2) {
      unawaited(audio.playSfx('sfx_select_first.wav'));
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
      puzzle: _payload.puzzle,
      selectedOptionIds: selected,
      isDoubleTapConfirmed: doubleTapConfirmed,
    );

    if (res.isCorrect) {
      if (settings.hapticsEnabled) HapticFeedback.mediumImpact();
      unawaited(audio.playSfx('sfx_correct.wav', duckBgm: true));
      setState(() {
        _session = _session.markSolved();
        _sessionStreak++;
        _pendingDoubleTapId = null;
        _isCorrectFeedback = true;
        _feedbackBanner = settings.localeCode == 'id' ? 'Tepat!' : 'Solved!';
      });
      await _persistOutcome(isSolved: true, revealed: false);
      if (mounted) _showExplanationSheet(wasSolved: true);
    } else {
      if (settings.hapticsEnabled) HapticFeedback.heavyImpact();
      unawaited(audio.playSfx('sfx_wrong.wav'));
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
    final codexNum = int.tryParse(_payload.puzzle.codexId.split('_').last) ?? 1;
    final elapsed = DateTime.now().difference(_startedAt).inMilliseconds;

    if (_payload.canonicalSignature != null) {
      await db.commitProceduralOutcome(
        profileId: 'local_default',
        signature: _payload.canonicalSignature!,
        templateId: _payload.templateId ?? 'procedural',
        tier: _payload.puzzle.tier.index + 1,
        assisted: _hintVisible || revealed,
        dateUtc: DateTime.now().toUtc().toIso8601String().substring(0, 10),
        requestedInsight: isSolved && !revealed ? 10 : 0,
        idempotencyKey: 'proc_${_payload.canonicalSignature}_$now',
        nowEpochMs: now,
      );
    } else {
      await db.commitStoryResolution(
        profileId: 'local_default',
        attemptId: 'att_${_payload.puzzle.id}_$now',
        puzzleId: _payload.puzzle.id,
        act: _payload.puzzle.act,
        codex: codexNum,
        entryPath: _payload.entryPath,
        mode: _payload.mode,
        result: isSolved
            ? (_hintVisible ? 'assisted' : 'independent')
            : 'unresolved',
        isSolved: isSolved,
        wrongCount: _session.wrongAttempts,
        hintsUsed: _hintVisible ? 1 : 0,
        revealed: revealed,
        activeDurationMs: elapsed,
        idempotencyKey: 'story_${_payload.puzzle.id}',
        insightDelta: isSolved && !revealed ? 15 : 0,
        xpEventId: 'xp_${_payload.puzzle.id}',
        xpDelta: isSolved && !revealed ? 25 : 0,
        nowEpochMs: now,
      );

      if (_payload.codexId != null && _payload.codexSlot != null) {
        await db.advanceCodexFrontier(
          _payload.codexId!,
          (_payload.codexSlot! + 1).clamp(1, 50),
        );
        if (isSolved && _payload.codexSlot == 50) {
          await db.grantCodexSealIfComplete(
            codexNum: codexNum,
            codexId: _payload.codexId!,
            sealId: 'symbol_knowledge_${codexNum.toString().padLeft(2, '0')}',
            nowEpochMs: now,
          );
        }
      }
    }

    await db.recordSelectionEpisode(
      episodeId: 'ep_${_payload.puzzle.id}_$now',
      puzzleId: _payload.puzzle.id,
      codexId: _payload.puzzle.codexId,
      category: _payload.puzzle.primitive.name,
      mechanic: _payload.puzzle.interaction.name,
      templateId: _payload.templateId ?? _payload.puzzle.id,
      tier: _payload.puzzle.tier.index + 1,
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
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
      ),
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
              _payload.puzzle.explanation.resolve(settings.localeCode),
              style: Theme.of(context).textTheme.bodyLarge,
            ),
            const SizedBox(height: 20),
            SizedBox(
              width: double.infinity,
              child: FlorentineButton(
                palette: p,
                icon: Icons.arrow_forward_rounded,
                label: settings.localeCode == 'id'
                    ? 'Eksperimen Berikutnya'
                    : 'Next Experiment',
                onPressed: () async {
                  Navigator.of(ctx).pop();
                  await _loadNextExperiment();
                },
              ),
            ),
            const SizedBox(height: 8),
            SizedBox(
              width: double.infinity,
              height: 44,
              child: TextButton(
                onPressed: () {
                  Navigator.of(ctx).pop();
                  context.pop();
                },
                child: Text(
                  settings.localeCode == 'id'
                      ? 'Kembali ke Hub'
                      : 'Back to Hub',
                  style: TextStyle(color: p.inkSecondary),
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
    final puzzle = _payload.puzzle;

    final progressLabel = widget.sessionKind == PlaySessionKind.chronicle
        ? '${_payload.codexSlot ?? 1} / 50'
        : 'Streak $_sessionStreak';

    final interactionHint = switch (puzzle.interaction) {
      InteractionType.singleTap =>
        settings.localeCode == 'id' ? '1 Ketukan' : 'Single Tap',
      InteractionType.doubleTap =>
        settings.localeCode == 'id'
            ? 'Ketuk 2x Kartu yang Sama'
            : 'Double Tap Same Card',
      InteractionType.sequentialPair =>
        settings.localeCode == 'id'
            ? 'Pilih 2 Kartu Berurutan'
            : 'Tap 2 Cards in Order',
    };

    return Scaffold(
      body: ParchmentBackdrop(
        mode: settings.themeMode,
        child: SafeArea(
          child: Padding(
            padding: const EdgeInsets.fromLTRB(24, 14, 24, 18),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    TouchLink(
                      onTap: () => context.pop(),
                      child: Text(
                        settings.localeCode == 'id' ? '<- Kembali' : '<- Leave',
                        style: TextStyle(
                          fontFamily: 'CormorantGaramond',
                          fontStyle: FontStyle.italic,
                          fontSize: 16,
                          color: p.inkSecondary,
                        ),
                      ),
                    ),
                    Text(
                      progressLabel,
                      style: Theme.of(context).textTheme.labelSmall
                          ?.copyWith(fontSize: 11.5, color: p.inkPrimary),
                    ),
                  ],
                ),
                const SizedBox(height: 6),
                Text(
                  puzzle.prompt.resolve(settings.localeCode),
                  style: Theme.of(context).textTheme.titleLarge
                      ?.copyWith(fontSize: 24),
                ),
                const SizedBox(height: 4),
                Text(
                  interactionHint,
                  style: TextStyle(
                    fontFamily: 'CormorantGaramond',
                    fontStyle: FontStyle.italic,
                    fontSize: 14.5,
                    color: p.accentSecondary,
                  ),
                ),
                const SizedBox(height: 12),
                Semantics(
                  label: 'Puzzle visual canvas for ${puzzle.primitive.name}',
                  child: Column(
                    children: [
                      SizedBox(
                        height: 148,
                        width: double.infinity,
                        child: AnimatedSwitcher(
                          duration: const Duration(milliseconds: 220),
                          child: RepaintBoundary(
                            key: ValueKey(puzzle.id),
                            child: CustomPaint(
                              size: Size.infinite,
                              painter: PrimitiveCanvasPainter(
                                puzzle: puzzle,
                                palette: p,
                              ),
                            ),
                          ),
                        ),
                      ),
                      const SizedBox(height: 6),
                      CustomPaint(
                        size: const Size(double.infinity, 10),
                        painter: _VitruvianScaleBarPainter(
                          inkColor: p.inkPrimary.withValues(alpha: 0.45),
                        ),
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 10),
                if (_hintVisible)
                  ManuscriptCard(
                    palette: p,
                    padding: const EdgeInsets.symmetric(
                      horizontal: 14,
                      vertical: 10,
                    ),
                    child: Row(
                      children: [
                        SvgPicture.asset(
                          'assets/ui/ui_hint.svg',
                          width: 18,
                          height: 18,
                          colorFilter: ColorFilter.mode(
                            p.accentSecondary,
                            BlendMode.srcIn,
                          ),
                        ),
                        const SizedBox(width: 10),
                        Expanded(
                          child: Text(
                            puzzle.hint.resolve(settings.localeCode),
                            style: Theme.of(context).textTheme.bodyMedium,
                          ),
                        ),
                      ],
                    ),
                  ),
                if (_feedbackBanner != null)
                  Padding(
                    padding: const EdgeInsets.only(top: 6),
                    child: Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 12,
                        vertical: 8,
                      ),
                      decoration: BoxDecoration(
                        color:
                            (_isCorrectFeedback ? p.stateCorrect : p.stateWrong)
                                .withValues(alpha: 0.10),
                        borderRadius: BorderRadius.circular(10),
                        border: Border.all(
                          color:
                              (_isCorrectFeedback
                                      ? p.stateCorrect
                                      : p.stateWrong)
                                  .withValues(alpha: 0.45),
                        ),
                      ),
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
                  ),
                const SizedBox(height: 12),
                Expanded(
                  child: Column(
                    children: [
                      for (
                        var row = 0;
                        row < (puzzle.options.length + 1) ~/ 2;
                        row++
                      ) ...[
                        if (row > 0) const SizedBox(height: 12),
                        Expanded(
                          child: Row(
                            children: [
                              for (var col = 0; col < 2; col++) ...[
                                if (col > 0) const SizedBox(width: 12),
                                if (row * 2 + col < puzzle.options.length)
                                  Expanded(
                                    child: Builder(
                                      builder: (context) {
                                        final opt =
                                            puzzle.options[row * 2 + col];
                                        final seqIndex = _selectedIds.indexOf(
                                          opt.optionId,
                                        );
                                        final isPending =
                                            _pendingDoubleTapId ==
                                                opt.optionId ||
                                            seqIndex >= 0;
                                        return Semantics(
                                          container: true,
                                          button: true,
                                          label: opt.label.resolve(
                                            settings.localeCode,
                                          ),
                                          child: InkWell(
                                            key: Key('option_${opt.optionId}'),
                                            borderRadius: BorderRadius.circular(
                                              14,
                                            ),
                                            onTap: () =>
                                                _onOptionTap(opt.optionId),
                                            child: ManuscriptCard(
                                              palette: p,
                                              highlighted: isPending,
                                              showFlourish: isPending,
                                              padding: const EdgeInsets.all(8),
                                              child: Stack(
                                                children: [
                                                  Positioned.fill(
                                                    child: RepaintBoundary(
                                                      child: CustomPaint(
                                                        painter:
                                                            OptionTilePainter(
                                                              puzzle: puzzle,
                                                              option: opt,
                                                              palette: p,
                                                              localeCode: settings
                                                                  .localeCode,
                                                            ),
                                                      ),
                                                    ),
                                                  ),
                                                  if (seqIndex >= 0)
                                                    Positioned(
                                                      top: 0,
                                                      left: 0,
                                                      child: CircleAvatar(
                                                        radius: 10,
                                                        backgroundColor:
                                                            p.accentSecondary,
                                                        child: Text(
                                                          '${seqIndex + 1}',
                                                          style:
                                                              const TextStyle(
                                                                fontSize: 11,
                                                                color: Colors
                                                                    .white,
                                                                fontWeight:
                                                                    FontWeight
                                                                        .bold,
                                                              ),
                                                        ),
                                                      ),
                                                    ),
                                                ],
                                              ),
                                            ),
                                          ),
                                        );
                                      },
                                    ),
                                  )
                                else
                                  const Spacer(),
                              ],
                            ],
                          ),
                        ),
                      ],
                    ],
                  ),
                ),
                Row(
                  children: [
                    if (_session.freeHintUnlocked && !_hintVisible)
                      Expanded(
                        child: OutlinedButton.icon(
                          onPressed: () {
                            unawaited(
                              ref
                                  .read(audioControllerProvider)
                                  .playSfx('sfx_hint_reveal.wav'),
                            );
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

class _VitruvianScaleBarPainter extends CustomPainter {
  final Color inkColor;

  const _VitruvianScaleBarPainter({required this.inkColor});

  @override
  void paint(Canvas canvas, Size size) {
    final paint = Paint()
      ..color = inkColor
      ..strokeWidth = 0.75;
    final y = size.height / 2;
    canvas.drawLine(Offset(12, y), Offset(size.width - 12, y), paint);
    for (var i = 0; i <= 4; i++) {
      final x = 12 + (size.width - 24) * (i / 4);
      final tickHalf = i == 2 ? 4.0 : 2.5;
      canvas.drawLine(Offset(x, y - tickHalf), Offset(x, y + tickHalf), paint);
    }
  }

  @override
  bool shouldRepaint(covariant _VitruvianScaleBarPainter oldDelegate) =>
      oldDelegate.inkColor != inkColor;
}
