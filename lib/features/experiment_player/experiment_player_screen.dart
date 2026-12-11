import 'dart:async';
import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_svg/flutter_svg.dart';
import 'package:go_router/go_router.dart';

import '../../core/assets/dvs_assets.dart';
import '../../core/audio/audio_controller.dart';
import '../../core/monetization/store_catalog.dart';
import '../../core/router/app_router.dart';
import '../../core/settings/app_settings.dart';
import '../../core/theme/app_theme.dart';
import '../../core/widgets/florentine_widgets.dart';
import '../../engine/sense_engine.dart';
import '../../l10n/app_localizations.dart';
import '../../l10n/puzzle_copy_15.dart';
import '../app_state/app_providers.dart';
import '../app_state/session_coordinator.dart';
import 'primitive_painter.dart';
import 'revelation_overlay.dart';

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

class _ExperimentPlayerScreenState extends ConsumerState<ExperimentPlayerScreen>
    with TickerProviderStateMixin {
  late ActiveExperimentPayload _payload;
  late ExperimentSessionState _session;
  late final AnimationController _ahaController;
  late final AnimationController _shakeController;
  final List<String> _selectedIds = [];
  String? _pendingDoubleTapId;
  bool _hintVisible = false;
  String? _feedbackBanner;
  bool _isCorrectFeedback = false;
  late DateTime _startedAt;
  int _sessionStreak = 0;
  int _episodeCounter = 1;
  int _madnessLives = 3;
  bool _madnessAdContinueUsed = false;

  bool get _isMadness => _payload.mode == 'brain_madness';
  bool get _isZen => _payload.mode == 'zen';
  bool get _isEndless => _payload.mode == 'infinite_mixed';
  bool get _isTrial => _payload.mode.startsWith('mastery_trial_');
  bool get _isWeeklyGrand => _payload.mode == 'weekly_grand';
  bool get _isFinalEnigma => _payload.mode.startsWith('final_enigma');
  bool get _isSeasonalFolio => _payload.mode.startsWith('seasonal_');

  BgmMood _resolveMoodForPayload(ActiveExperimentPayload p) {
    if (p.mode == 'brain_madness') return BgmMood.madness;
    if (p.mode == 'zen') return BgmMood.zen;
    if (p.mode.startsWith('final_enigma')) return BgmMood.enigma;
    if (p.mode == 'infinite_mixed' || p.mode == 'weekly_grand') {
      return BgmMood.canon;
    }
    if (widget.sessionKind == PlaySessionKind.chronicle) {
      return switch (p.puzzle.act) {
        1 => BgmMood.chamber,
        2 => BgmMood.goldenRatio,
        _ => BgmMood.nocturne,
      };
    }
    return BgmMood.chamber;
  }

  @override
  void initState() {
    super.initState();
    _ahaController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 850),
    );
    _shakeController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 280),
    );
    _payload = widget.initialPayload;
    _resetForPayload(_payload);
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (mounted) {
        unawaited(
          ref
              .read(audioControllerProvider)
              .playBgm(_resolveMoodForPayload(_payload)),
        );
      }
    });
  }

  @override
  void dispose() {
    _ahaController.dispose();
    _shakeController.dispose();
    super.dispose();
  }

  void _resetForPayload(ActiveExperimentPayload next) {
    _ahaController.value = 0.0;
    _shakeController.value = 0.0;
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
      installSalt: ref.read(appSettingsProvider).installSalt,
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
        if (_isWeeklyGrand) {
          final currentSlot = _payload.codexSlot ?? 1;
          final nextSlot = currentSlot >= 5 ? 1 : currentSlot + 1;
          final weekKey = AppSettingsState.currentUtcWeekKey();
          final seed = ProceduralPuzzleGenerator.derivePersonalSeed(
            installSalt: 'weekly_grand_v1',
            mode: weekKey,
            episodeIndex: nextSlot,
          );
          final tier = DifficultyTier.values[nextSlot.clamp(1, 5)];
          final gen = ref
              .read(senseEngineProvider)
              .proceduralGenerator
              .generate(seed: seed, tier: tier);
          next = ActiveExperimentPayload(
            puzzle: gen.puzzle,
            mode: 'weekly_grand',
            entryPath: 'weekly',
            codexSlot: nextSlot,
            canonicalSignature: gen.canonicalSignature,
            templateId: gen.templateId,
          );
          break;
        }
        if (_payload.mode.startsWith('collector_folio_')) {
          final folioIdx = int.tryParse(_payload.mode.split('_').last) ?? 0;
          final nextStudy = (_payload.codexSlot ?? 1) + 1;
          if (nextStudy > 5 &&
              !ref.read(appSettingsProvider).ownsFolio(folioIdx)) {
            _showFolioPaywallSheet(folioIdx);
            return;
          }
          next = loader.loadCollectorFolioStudy(
            folioIndex: folioIdx,
            episodeCounter: nextStudy,
          );
          break;
        }
        if (_payload.mode == 'final_enigma') {
          final nextStage = ((_payload.codexSlot ?? 1) + 1).clamp(1, 3);
          next = loader.loadFinalEnigmaStage(nextStage);
          break;
        }
        final nextTierIdx = _isEndless
            ? (_payload.puzzle.tier.index +
                      (_sessionStreak > 0 && _sessionStreak % 2 == 0 ? 1 : 0))
                  .clamp(0, DifficultyTier.values.length - 1)
            : _payload.puzzle.tier.index;
        next = loader.loadNextInfinitum(
          mode: _payload.mode,
          episodeCounter: _episodeCounter,
          tier: DifficultyTier.values[nextTierIdx],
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
        unawaited(audio.vibrate(DvsHapticPattern.tick));
        unawaited(audio.playSfx('sfx_select_first.wav'));
        setState(() {
          _pendingDoubleTapId = optionId;
          _feedbackBanner = AppLocalizations.of(context)!.playerTapConfirm;
          _isCorrectFeedback = true;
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
      unawaited(audio.vibrate(DvsHapticPattern.tick));
      unawaited(audio.playSfx('sfx_select_first.wav'));
      setState(() {
        _feedbackBanner = AppLocalizations.of(context)!.playerSelectPair;
        _isCorrectFeedback = true;
      });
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
      final correctPattern = _isFinalEnigma
          ? DvsHapticPattern.grandResonance
          : ((_isSeasonalFolio || ((_sessionStreak + 1) % 5 == 0))
                ? DvsHapticPattern.waxStamp
                : DvsHapticPattern.correct);
      unawaited(audio.vibrate(correctPattern));
      unawaited(audio.playSfx('sfx_correct.wav', duckBgm: true));
      unawaited(_ahaController.forward(from: 0.0));
      if (_payload.puzzle.primitive == VisualPrimitive.rhythm) {
        unawaited(
          Future<void>.delayed(
            const Duration(milliseconds: 220),
            () => audio.playSfx('sfx_select_first.wav'),
          ),
        );
      }
      setState(() {
        _session = _session.markSolved();
        _sessionStreak++;
        _pendingDoubleTapId = null;
        _isCorrectFeedback = true;
        _feedbackBanner = settings.localeCode == 'id' ? 'Tepat!' : 'Solved!';
      });
      final actualGranted = await _persistOutcome(
        isSolved: true,
        revealed: false,
      );
      if (mounted && actualGranted > 0) {
        setState(() {
          _feedbackBanner = settings.localeCode == 'id'
              ? 'Tepat! +$actualGranted Insight'
              : 'Solved! +$actualGranted Insight';
        });
      }
      if (_payload.puzzle.primitive == VisualPrimitive.graphs ||
          _payload.puzzle.primitive == VisualPrimitive.scales ||
          _payload.puzzle.primitive == VisualPrimitive.rhythm) {
        await Future<void>.delayed(const Duration(milliseconds: 420));
      }
      if (mounted) _showExplanationSheet(wasSolved: true);
    } else {
      unawaited(audio.vibrate(DvsHapticPattern.wrong));
      unawaited(audio.playSfx('sfx_wrong.wav'));
      unawaited(_shakeController.forward(from: 0.0));
      final nextSession = _session.recordWrongAttempt();
      final isPenaltyExempt =
          _isZen ||
          _payload.mode == 'challenge_code' ||
          _payload.mode == 'final_enigma';
      final penalty = InsightEconomyRules.wrongPenaltyForAttempt(
        wrongAttempts: nextSession.wrongAttempts,
        isZenMode: isPenaltyExempt,
      );
      var deducted = 0;
      if (penalty > 0) {
        final now = DateTime.now().millisecondsSinceEpoch;
        deducted = await ref
            .read(databaseProvider)
            .applyWrongAttemptPenalty(
              profileId: 'local_default',
              idempotencyKey:
                  'pen_${_payload.puzzle.id}_${nextSession.wrongAttempts}_$now',
              penaltyAmount: penalty,
              referenceId: _payload.puzzle.id,
              nowEpochMs: now,
            );
      }
      if (!mounted) return;
      final penaltySuffix = deducted > 0 ? ' (-$deducted Insight)' : '';
      if (_isMadness) {
        final nextLives = (_madnessLives - 1).clamp(0, 3);
        setState(() {
          _madnessLives = nextLives;
          _session = nextSession;
          _pendingDoubleTapId = null;
          _isCorrectFeedback = false;
          _feedbackBanner = nextLives == 0
              ? (settings.localeCode == 'id'
                    ? '3 kesalahan — sesi berakhir.$penaltySuffix'
                    : '3 mistakes — run ended.$penaltySuffix')
              : (settings.localeCode == 'id'
                    ? 'Belum tepat · Sisa $nextLives nyawa$penaltySuffix'
                    : 'Not quite · $nextLives lives left$penaltySuffix');
        });
        if (nextLives == 0 && mounted) {
          _showMadnessGameOverSheet();
        }
        return;
      }
      setState(() {
        _session = nextSession;
        _pendingDoubleTapId = null;
        _isCorrectFeedback = false;
        _feedbackBanner = settings.localeCode == 'id'
            ? 'Belum tepat. Amati kembali aturannya.$penaltySuffix'
            : 'Not quite. Observe the pattern again.$penaltySuffix';
      });
    }
  }

  Future<void> _useHint() async {
    if (_hintVisible) return;
    final settings = ref.read(appSettingsProvider);
    final isId = settings.localeCode == 'id';
    final audio = ref.read(audioControllerProvider);

    if (settings.hasDailyFreeHintAvailable) {
      await ref.read(appSettingsProvider.notifier).consumeDailyFreeHint();
      unawaited(audio.vibrate(DvsHapticPattern.tick));
      unawaited(audio.playSfx('sfx_hint_reveal.wav'));
      if (mounted) {
        setState(() {
          _hintVisible = true;
          _isCorrectFeedback = true;
          _feedbackBanner = isId
              ? 'Petunjuk harian gratis digunakan (1/hari).'
              : 'Daily free hint used (1/day).';
        });
      }
      return;
    }

    if (settings.hintTokens > 0) {
      final used = await ref
          .read(appSettingsProvider.notifier)
          .consumeHintToken();
      if (used) {
        unawaited(audio.vibrate(DvsHapticPattern.tick));
        unawaited(audio.playSfx('sfx_hint_reveal.wav'));
        if (mounted) {
          setState(() {
            _hintVisible = true;
            _isCorrectFeedback = true;
            _feedbackBanner = isId
                ? '1 Token Petunjuk digunakan (Sisa: ${settings.hintTokens - 1}).'
                : '1 Hint Token used (${settings.hintTokens - 1} left).';
          });
        }
        return;
      }
    }

    final balance = ref.read(walletBalanceProvider).value ?? 0;
    const cost = InsightEconomyRules.hintCost;
    if (balance < cost) {
      unawaited(audio.vibrate(DvsHapticPattern.wrong));
      unawaited(audio.playSfx('sfx_wrong.wav'));
      _showLowInsightSheet(neededCost: cost, forSkip: false);
      return;
    }

    final now = DateTime.now().millisecondsSinceEpoch;
    await ref
        .read(databaseProvider)
        .applyWalletTransaction(
          profileId: 'local_default',
          idempotencyKey: 'hint_${_payload.puzzle.id}_$now',
          delta: -cost,
          source: 'paid_hint',
          referenceId: _payload.puzzle.id,
          nowEpochMs: now,
        );
    unawaited(audio.vibrate(DvsHapticPattern.tick));
    unawaited(audio.playSfx('sfx_hint_reveal.wav'));
    if (mounted) {
      setState(() {
        _hintVisible = true;
        _isCorrectFeedback = true;
        _feedbackBanner = isId
            ? 'Petunjuk dibuka (-$cost Insight).'
            : 'Hint revealed (-$cost Insight).';
      });
    }
  }

  Future<void> _useSkip() async {
    final audio = ref.read(audioControllerProvider);
    final balance = ref.read(walletBalanceProvider).value ?? 0;
    const cost = InsightEconomyRules.skipCost;

    if (balance < cost) {
      unawaited(audio.vibrate(DvsHapticPattern.wrong));
      unawaited(audio.playSfx('sfx_wrong.wav'));
      _showLowInsightSheet(neededCost: cost, forSkip: true);
      return;
    }

    final now = DateTime.now().millisecondsSinceEpoch;
    await ref
        .read(databaseProvider)
        .applyWalletTransaction(
          profileId: 'local_default',
          idempotencyKey: 'skip_${_payload.puzzle.id}_$now',
          delta: -cost,
          source: 'paid_skip',
          referenceId: _payload.puzzle.id,
          nowEpochMs: now,
        );
    unawaited(audio.vibrate(DvsHapticPattern.tick));
    unawaited(audio.playSfx('sfx_page_turn.wav'));
    setState(() => _session = _session.markSkipped());
    await _persistOutcome(isSolved: false, revealed: true);
    if (mounted) {
      _showExplanationSheet(wasSolved: false);
    }
  }

  void _showLowInsightSheet({required int neededCost, required bool forSkip}) {
    final settings = ref.read(appSettingsProvider);
    final p = DvsPalette.of(settings.themeMode);
    final isId = settings.localeCode == 'id';
    final balance = ref.read(walletBalanceProvider).value ?? 0;
    final canWatchAd = settings.rewardedRemainingToday > 0;
    final showStarter = !settings.starterOwned;
    final pouchPrice = StoreCatalog.priceOf(
      showStarter
          ? StoreCatalog.skuStarterSatchel
          : StoreCatalog.skuInsightPouchSmall,
      isIndonesian: isId,
    );

    showModalBottomSheet<void>(
      context: context,
      backgroundColor: p.bgSurface,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
      ),
      builder: (ctx) => Padding(
        padding: const EdgeInsets.fromLTRB(24, 24, 24, 30),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              'INSIGHT LEDGER',
              style: Theme.of(context).textTheme.labelSmall,
            ),
            const SizedBox(height: 6),
            Text(
              isId
                  ? 'Butuh $neededCost Insight (Saldo: $balance)'
                  : 'Need $neededCost Insight (Have: $balance)',
              style: Theme.of(context).textTheme.titleLarge,
            ),
            const SizedBox(height: 6),
            Text(
              isId
                  ? 'Pilih cara tercepat untuk melanjutkan kajian tanpa menunggu:'
                  : 'Choose the quickest way to continue your study without waiting:',
              style: Theme.of(context).textTheme.bodyMedium,
            ),
            const SizedBox(height: 16),
            if (canWatchAd) ...[
              SizedBox(
                width: double.infinity,
                child: FlorentineButton(
                  palette: p,
                  icon: Icons.play_circle_outline_rounded,
                  label: isId
                      ? 'Tonton Iklan (+25 Insight · Sisa ${settings.rewardedRemainingToday}/hari)'
                      : 'Watch Rewarded Ad (+25 Insight · ${settings.rewardedRemainingToday} left)',
                  onPressed: () async {
                    final slot = await ref
                        .read(appSettingsProvider.notifier)
                        .consumeDailyRewardedSlot();
                    if (slot <= 0) return;
                    final now = DateTime.now().millisecondsSinceEpoch;
                    final dateUtc = AppSettingsState.todayUtcDate();
                    await ref
                        .read(databaseProvider)
                        .applyWalletTransaction(
                          profileId: 'local_default',
                          idempotencyKey: 'rewarded_${dateUtc}_$slot',
                          delta: 25,
                          source: 'rewarded_ad',
                          referenceId: forSkip ? 'skip_rescue' : 'hint_rescue',
                          nowEpochMs: now,
                        );
                    if (!ctx.mounted) return;
                    Navigator.of(ctx).pop();
                    if (mounted) {
                      setState(() {
                        _isCorrectFeedback = true;
                        _feedbackBanner = isId
                            ? '+25 Insight ditambahkan. Silakan ketuk ${forSkip ? "Skip" : "Hint"} lagi.'
                            : '+25 Insight added. Tap ${forSkip ? "Skip" : "Hint"} again.';
                      });
                    }
                  },
                ),
              ),
              const SizedBox(height: 10),
            ],
            SizedBox(
              width: double.infinity,
              child: OutlinedButton.icon(
                icon: const Icon(Icons.auto_awesome_outlined, size: 18),
                label: Text(
                  showStarter
                      ? (isId
                            ? 'Apprentice\'s Satchel (+150 Ins) · $pouchPrice'
                            : 'Apprentice\'s Satchel (+150 Ins) · $pouchPrice')
                      : (isId
                            ? 'Scholar\'s Pouch (+150 Ins) · $pouchPrice'
                            : 'Scholar\'s Pouch (+150 Ins) · $pouchPrice'),
                ),
                onPressed: () async {
                  final now = DateTime.now().millisecondsSinceEpoch;
                  await ref
                      .read(databaseProvider)
                      .applyWalletTransaction(
                        profileId: 'local_default',
                        idempotencyKey: showStarter
                            ? 'starter_satchel_19k'
                            : 'insight_pouch_150_$now',
                        delta: 150,
                        source: showStarter
                            ? 'iap_starter_pack'
                            : 'iap_insight_pouch',
                        referenceId: showStarter
                            ? 'apprentice_satchel'
                            : 'pouch_150',
                        nowEpochMs: now,
                      );
                  if (showStarter) {
                    await ref
                        .read(appSettingsProvider.notifier)
                        .grantStarterPack();
                  }
                  if (!ctx.mounted) return;
                  Navigator.of(ctx).pop();
                  if (mounted) {
                    setState(() {
                      _isCorrectFeedback = true;
                      _feedbackBanner = isId
                          ? '+150 Insight diterima!'
                          : '+150 Insight granted!';
                    });
                  }
                },
              ),
            ),
          ],
        ),
      ),
    );
  }

  void _showFolioPaywallSheet(int folioIdx) {
    final settings = ref.read(appSettingsProvider);
    final p = DvsPalette.of(settings.themeMode);
    final isId = settings.localeCode == 'id';
    final isMaster = folioIdx == 3 || folioIdx == 5;
    final folioPrice = StoreCatalog.priceOf(
      isMaster ? StoreCatalog.skuFolioMaster : StoreCatalog.skuFolioStandard,
      isIndonesian: isId,
    );
    final collectorPrice = StoreCatalog.priceOf(
      StoreCatalog.skuCollectorEdition,
      isIndonesian: isId,
    );

    showModalBottomSheet<void>(
      context: context,
      isDismissible: false,
      enableDrag: false,
      backgroundColor: p.bgSurface,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
      ),
      builder: (ctx) => Padding(
        padding: const EdgeInsets.fromLTRB(24, 24, 24, 30),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              'COLLECTOR\'S FOLIO · 5 FREE PREVIEW COMPLETE',
              style: Theme.of(context).textTheme.labelSmall,
            ),
            const SizedBox(height: 6),
            Text(
              isId
                  ? 'Buka Seluruh Kajian Eksklusif'
                  : 'Unlock All Exclusive Studies',
              style: Theme.of(context).textTheme.titleLarge,
            ),
            const SizedBox(height: 6),
            Text(
              isId
                  ? 'Anda telah menyelesaikan 5 pratinjau gratis Folio ini. Buka edisi penuh untuk melanjutkan seluruh studi mekanik eksklusifnya.'
                  : 'You have completed the 5 free preview studies of this Folio. Unlock the full volume to continue every exclusive study.',
              style: Theme.of(context).textTheme.bodyMedium,
            ),
            const SizedBox(height: 16),
            SizedBox(
              width: double.infinity,
              child: FlorentineButton(
                palette: p,
                icon: Icons.menu_book_rounded,
                label: isId
                    ? 'Buka Folio Penuh · $folioPrice'
                    : 'Unlock Full Folio · $folioPrice',
                onPressed: () async {
                  await ref
                      .read(appSettingsProvider.notifier)
                      .unlockFolio(folioIdx);
                  if (!ctx.mounted) return;
                  Navigator.of(ctx).pop();
                  await _loadNextExperiment();
                },
              ),
            ),
            const SizedBox(height: 10),
            SizedBox(
              width: double.infinity,
              child: OutlinedButton.icon(
                icon: const Icon(Icons.workspace_premium_outlined, size: 18),
                label: Text(
                  isId
                      ? 'Collector\'s Edition (Semua Folio + 10 Ambient) · $collectorPrice'
                      : 'Collector\'s Edition (All Folios + 10 Ambients) · $collectorPrice',
                  overflow: TextOverflow.ellipsis,
                ),
                onPressed: () async {
                  await ref
                      .read(appSettingsProvider.notifier)
                      .grantPatronageEntitlement(
                        collector: true,
                        silence: true,
                        portrait: true,
                      );
                  if (!ctx.mounted) return;
                  Navigator.of(ctx).pop();
                  await _loadNextExperiment();
                },
              ),
            ),
            const SizedBox(height: 6),
            SizedBox(
              width: double.infinity,
              child: TextButton(
                onPressed: () {
                  Navigator.of(ctx).pop();
                  context.safePop();
                },
                child: Text(
                  isId ? 'Kembali ke Arsip' : 'Back to Archive',
                  style: TextStyle(color: p.inkSecondary),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  void _showMadnessGameOverSheet() {
    final settings = ref.read(appSettingsProvider);
    final p = DvsPalette.of(settings.themeMode);
    final isId = settings.localeCode == 'id';
    final balance = ref.read(walletBalanceProvider).value ?? 0;
    const continueCost = InsightEconomyRules.madnessContinueCost;
    final canContinue = balance >= continueCost;
    final canAdContinue =
        !_madnessAdContinueUsed && settings.rewardedRemainingToday > 0;
    final nextMilestone = _sessionStreak < 5
        ? 5
        : (_sessionStreak < 10 ? 10 : (_sessionStreak < 20 ? 20 : 0));
    final milestoneReward = nextMilestone == 5
        ? 5
        : (nextMilestone == 10 ? 15 : 30);
    showModalBottomSheet<void>(
      context: context,
      isDismissible: false,
      enableDrag: false,
      backgroundColor: p.bgSurface,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
      ),
      builder: (ctx) => Padding(
        padding: const EdgeInsets.fromLTRB(24, 24, 24, 32),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              'BRAIN MADNESS',
              style: Theme.of(context).textTheme.labelSmall,
            ),
            const SizedBox(height: 6),
            Text(
              isId
                  ? 'Sesi Berakhir (3 Kesalahan)'
                  : 'Run Complete (3 Mistakes)',
              style: Theme.of(context).textTheme.titleLarge,
            ),
            const SizedBox(height: 8),
            Text(
              isId
                  ? 'Streak dicapai: $_sessionStreak eksperimen.'
                  : 'Streak reached: $_sessionStreak studies.',
              style: Theme.of(context).textTheme.bodyLarge,
            ),
            if (nextMilestone > 0 && _sessionStreak > 0) ...[
              const SizedBox(height: 4),
              Text(
                isId
                    ? '${nextMilestone - _sessionStreak} studi lagi menuju Milestone Streak $nextMilestone (+$milestoneReward Insight)!'
                    : '${nextMilestone - _sessionStreak} more to reach Streak $nextMilestone Milestone (+$milestoneReward Insight)!',
                style: TextStyle(
                  fontFamily: 'CormorantGaramond',
                  fontStyle: FontStyle.italic,
                  fontSize: 14.5,
                  color: p.accentSecondary,
                ),
              ),
            ],
            const SizedBox(height: 16),
            SizedBox(
              width: double.infinity,
              child: FlorentineButton(
                palette: p,
                icon: Icons.favorite_outline_rounded,
                label: canContinue
                    ? (isId
                          ? 'Lanjut (+1 Nyawa) · $continueCost Insight'
                          : 'Continue (+1 Life) · $continueCost Insight')
                    : (isId
                          ? 'Lanjut · $continueCost Insight (Saldo: $balance)'
                          : 'Continue · $continueCost Insight (Have: $balance)'),
                onPressed: canContinue
                    ? () async {
                        final now = DateTime.now().millisecondsSinceEpoch;
                        await ref
                            .read(databaseProvider)
                            .applyWalletTransaction(
                              profileId: 'local_default',
                              idempotencyKey: 'madness_cont_$now',
                              delta: -continueCost,
                              source: 'madness_continue',
                              referenceId: _payload.puzzle.id,
                              nowEpochMs: now,
                            );
                        if (!ctx.mounted) return;
                        Navigator.of(ctx).pop();
                        setState(() {
                          _madnessLives = 1;
                          _feedbackBanner = isId
                              ? 'Nyawa dipulihkan (-$continueCost Insight).'
                              : 'Life restored (-$continueCost Insight).';
                          _isCorrectFeedback = true;
                        });
                      }
                    : null,
              ),
            ),
            if (canAdContinue) ...[
              const SizedBox(height: 8),
              SizedBox(
                width: double.infinity,
                child: OutlinedButton.icon(
                  icon: const Icon(Icons.play_circle_outline_rounded, size: 18),
                  label: Text(
                    isId
                        ? 'Selamatkan Streak · Tonton Iklan (1x/sesi)'
                        : 'Save Streak · Watch Rewarded Ad (1x/run)',
                  ),
                  onPressed: () async {
                    final slot = await ref
                        .read(appSettingsProvider.notifier)
                        .consumeDailyRewardedSlot();
                    if (slot <= 0 || !ctx.mounted) return;
                    Navigator.of(ctx).pop();
                    setState(() {
                      _madnessAdContinueUsed = true;
                      _madnessLives = 1;
                      _feedbackBanner = isId
                          ? 'Streak diselamatkan melalui iklan (+1 Nyawa).'
                          : 'Streak saved via Rewarded Ad (+1 Life).';
                      _isCorrectFeedback = true;
                    });
                  },
                ),
              ),
            ],
            const SizedBox(height: 10),
            SizedBox(
              width: double.infinity,
              child: OutlinedButton.icon(
                icon: const Icon(Icons.refresh_rounded, size: 18),
                label: Text(
                  isId
                      ? 'Mulai Ulang dari 0 (Gratis)'
                      : 'Restart from 0 (Free)',
                ),
                onPressed: () async {
                  Navigator.of(ctx).pop();
                  setState(() {
                    _madnessLives = 3;
                    _sessionStreak = 0;
                    _madnessAdContinueUsed = false;
                  });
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
                  isId ? 'Kembali ke Hub' : 'Back to Hub',
                  style: TextStyle(color: p.inkSecondary),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Future<int> _persistOutcome({
    required bool isSolved,
    required bool revealed,
  }) async {
    final db = ref.read(databaseProvider);
    final now = DateTime.now().millisecondsSinceEpoch;
    final codexNum = int.tryParse(_payload.puzzle.codexId.split('_').last) ?? 1;
    final elapsed = DateTime.now().difference(_startedAt).inMilliseconds;

    if (_payload.mode == 'challenge_code') {
      // AGENTS.md §4.2: Challenge Code grants 0 Insight, 0 XP, 0 Story Credit.
      return 0;
    }

    final isRewardEligible =
        _payload.mode != 'challenge_code' && _payload.mode != 'final_enigma';
    final solveReward = isSolved && !revealed && isRewardEligible
        ? InsightEconomyRules.solveRewardForWrongAttempts(
            _session.wrongAttempts,
          )
        : 0;

    var actualInsightGranted = 0;

    if (_payload.canonicalSignature != null) {
      actualInsightGranted = await db.commitProceduralOutcome(
        profileId: 'local_default',
        signature: _payload.canonicalSignature!,
        templateId: _payload.templateId ?? 'procedural',
        tier: _payload.puzzle.tier.index + 1,
        assisted: _hintVisible || revealed,
        dateUtc: DateTime.now().toUtc().toIso8601String().substring(0, 10),
        requestedInsight: solveReward,
        idempotencyKey: 'proc_${_payload.canonicalSignature}_$now',
        nowEpochMs: now,
      );
    } else {
      final storyCommit = await db.commitStoryResolution(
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
        insightDelta: solveReward,
        xpEventId: 'xp_${_payload.puzzle.id}',
        xpDelta: isSolved && !revealed ? 25 : 0,
        nowEpochMs: now,
      );
      actualInsightGranted = storyCommit.insightApplied ? solveReward : 0;

      if (_payload.codexId != null && _payload.codexSlot != null) {
        await db.advanceCodexFrontier(
          _payload.codexId!,
          (_payload.codexSlot! + 1).clamp(1, 50),
        );
        if (isSolved && _payload.codexSlot == 50) {
          final granted = await db.grantCodexSealIfComplete(
            codexNum: codexNum,
            codexId: _payload.codexId!,
            sealId: 'symbol_knowledge_${codexNum.toString().padLeft(2, '0')}',
            nowEpochMs: now,
          );
          if (granted && mounted) {
            final settings = ref.read(appSettingsProvider);
            final isId = settings.localeCode == 'id';
            await showRevelationModal(
              context,
              palette: DvsPalette.of(settings.themeMode),
              eyebrow: isId
                  ? 'SEGEL PENGETAHUAN TERBUKA'
                  : 'KNOWLEDGE SEAL GRANTED',
              title: isId
                  ? 'Codex $codexNum Tuntas'
                  : 'Codex $codexNum Complete',
              subtitle: isId
                  ? 'Fragmen baru dari The Lost Manuscript kini tersimpan di Arsip Anda.'
                  : 'A new fragment of The Lost Manuscript has been preserved in your Archive.',
              svgAsset: DvsAssets.knowledgeSeals[(codexNum - 1).clamp(0, 20)],
              actionLabel: isId ? 'Lanjutkan' : 'Continue',
            );
          }
        }
      }

      if (isSolved && storyCommit.uniqueActSolves >= 350) {
        final act = _payload.puzzle.act.clamp(1, 3);
        final actGranted = await db.grantSpecialSeal(
          codexId: 'act_$act',
          sealId: 'symbol_act_$act',
          nowEpochMs: now,
        );
        if (actGranted && mounted) {
          final settings = ref.read(appSettingsProvider);
          final isId = settings.localeCode == 'id';
          await showRevelationModal(
            context,
            palette: DvsPalette.of(settings.themeMode),
            eyebrow: isId ? 'SEGEL BABAK TERBUKA' : 'ACT SEAL GRANTED',
            title: isId
                ? 'Babak ${toRoman(act)} Tuntas'
                : 'Act ${toRoman(act)} Complete',
            subtitle: isId
                ? 'Seluruh 350 studi pada Babak ${toRoman(act)} telah terselesaikan.'
                : 'All 350 studies of Act ${toRoman(act)} have been mastered.',
            svgAsset: DvsAssets.actSealAsset(act),
            actionLabel: isId ? 'Lanjutkan' : 'Continue',
          );
        }
      }
    }

    if (isSolved &&
        _payload.mode == 'final_enigma' &&
        (_payload.codexSlot ?? 1) >= 3) {
      final granted = await db.grantSpecialSeal(
        codexId: 'final_enigma',
        sealId: 'symbol_enigma',
        nowEpochMs: now,
      );
      if (granted && mounted) {
        final settings = ref.read(appSettingsProvider);
        final isId = settings.localeCode == 'id';
        await showRevelationModal(
          context,
          palette: DvsPalette.of(settings.themeMode),
          eyebrow: 'THE FINAL ENIGMA',
          title: isId ? 'Segel Enigma Terungkap' : 'Enigma Seal Revealed',
          subtitle: isId
              ? 'Anda telah menuntaskan tiga tahap Final Enigma dalam keheningan.'
              : 'You have completed all three stages of The Final Enigma in stillness.',
          svgAsset: DvsAssets.enigmaSeal,
          actionLabel: isId ? 'Selesai' : 'Complete',
        );
      }
    }

    if (isSolved) {
      await ref
          .read(appSettingsProvider.notifier)
          .recordSolveTelemetry(
            firstTryNoHint: _session.wrongAttempts == 0 && !_hintVisible,
            madnessStreak: _isMadness ? _sessionStreak : null,
          );

      if (_isMadness &&
          (_sessionStreak == 5 ||
              _sessionStreak == 10 ||
              _sessionStreak == 20)) {
        final bonus = _sessionStreak == 5
            ? 5
            : (_sessionStreak == 10 ? 15 : 30);
        final dateUtc = AppSettingsState.todayUtcDate();
        await db.applyWalletTransaction(
          profileId: 'local_default',
          idempotencyKey: 'madness_milestone_${dateUtc}_$_sessionStreak',
          delta: bonus,
          source: 'madness_milestone',
          referenceId: 'streak_$_sessionStreak',
          nowEpochMs: now,
        );
      }

      if (_payload.mode == 'daily_mystery') {
        await ref.read(appSettingsProvider.notifier).markDailySunCompleted();
      }

      if (_payload.mode == 'seasonal_folio') {
        final ev = AppSettingsState.currentSeasonalEvent();
        await ref
            .read(appSettingsProvider.notifier)
            .markSeasonalSealClaimed(ev.id);
        final granted = await db.grantSpecialSeal(
          codexId: ev.id,
          sealId: ev.id,
          nowEpochMs: now,
        );
        if (granted && mounted) {
          final isId = ref.read(appSettingsProvider).localeCode == 'id';
          await showRevelationModal(
            context,
            palette: DvsPalette.of(ref.read(appSettingsProvider).themeMode),
            eyebrow: 'SEASONAL FOLIO',
            title: isId ? ev.titleId : ev.titleEn,
            subtitle: isId
                ? 'Segel Musiman telah tersimpan dalam arsip kenang-kenangan Anda.'
                : 'Your Seasonal Seal has been preserved in your keepsake archive.',
            svgAsset: DvsAssets.actSealAsset(3),
            actionLabel: isId ? 'Selesai' : 'Complete',
          );
        }
      }

      if (_isWeeklyGrand && (_payload.codexSlot ?? 1) >= 5) {
        final settings = ref.read(appSettingsProvider);
        if (!settings.isWeeklyClaimedThisWeek) {
          final weekKey = AppSettingsState.currentUtcWeekKey();
          await db.applyWalletTransaction(
            profileId: 'local_default',
            idempotencyKey: 'weekly_grand_$weekKey',
            delta: 20,
            source: 'weekly_grand_study',
            referenceId: weekKey,
            nowEpochMs: now,
          );
          await ref.read(appSettingsProvider.notifier).markWeeklyGrandClaimed();
        }
        if (mounted) {
          final isId = ref.read(appSettingsProvider).localeCode == 'id';
          await showRevelationModal(
            context,
            palette: DvsPalette.of(ref.read(appSettingsProvider).themeMode),
            eyebrow: 'WEEKLY GRAND STUDY',
            title: isId
                ? '5 / 5 Studi Mingguan Tuntas'
                : '5 / 5 Weekly Study Complete',
            subtitle: isId
                ? 'Anda menaklukkan rangkaian pekan ini (+20 Insight).'
                : 'You mastered this week\'s five-study chain (+20 Insight).',
            svgAsset: DvsAssets.actSealAsset(2),
            actionLabel: isId ? 'Lanjutkan' : 'Continue',
          );
        }
      }

      ref.invalidate(mindIdentityProvider);
      ref.invalidate(mindDossierProvider);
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
    return actualInsightGranted;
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
                      ? AppLocalizations.of(context)!.discoveryComplete
                      : AppLocalizations.of(context)!.solutionRevealed,
                  style: Theme.of(context).textTheme.titleLarge,
                ),
              ],
            ),
            const SizedBox(height: 12),
            Text(
              PuzzleCopy15.resolveExplanation(
                _payload.puzzle,
                settings.localeCode,
                templateId: _payload.templateId,
              ),
              style: Theme.of(context).textTheme.bodyLarge,
            ),
            if (widget.sessionKind == PlaySessionKind.chronicle &&
                wasSolved &&
                (_payload.codexSlot ?? 0) > 0 &&
                (_payload.codexSlot ?? 0) % 10 == 0 &&
                (_payload.codexSlot ?? 0) < 50) ...[
              const SizedBox(height: 12),
              Container(
                padding: const EdgeInsets.all(12),
                decoration: BoxDecoration(
                  border: Border(
                    left: BorderSide(color: p.accentSecondary, width: 2.0),
                  ),
                ),
                child: Text(
                  settings.localeCode == 'id'
                      ? 'Marginalia (${_payload.codexSlot}/50): "Setiap garis yang kau pahami membuka halaman tersembunyi dari The Lost Manuscript."'
                      : 'Marginalia (${_payload.codexSlot}/50): "Every proportion you uncover loosens another leaf of The Lost Manuscript."',
                  style: TextStyle(
                    fontFamily: 'CormorantGaramond',
                    fontStyle: FontStyle.italic,
                    fontSize: 14.5,
                    color: p.accentSecondary,
                  ),
                ),
              ),
            ],
            const SizedBox(height: 20),
            if (wasSolved &&
                (_payload.mode == 'daily_mystery' ||
                    (_isWeeklyGrand && (_payload.codexSlot ?? 1) >= 5)) &&
                settings.rewardedRemainingToday > 0) ...[
              StatefulBuilder(
                builder: (bCtx, setBtnState) {
                  final bonusAmt = _payload.mode == 'daily_mystery' ? 10 : 20;
                  final isId = settings.localeCode == 'id';
                  return Padding(
                    padding: const EdgeInsets.only(bottom: 10),
                    child: SizedBox(
                      width: double.infinity,
                      child: OutlinedButton.icon(
                        icon: const Icon(
                          Icons.play_circle_outline_rounded,
                          size: 18,
                        ),
                        label: Text(
                          isId
                              ? 'Gandakan Hadiah (+$bonusAmt Insight · Iklan)'
                              : 'Double Reward (+$bonusAmt Insight · Ad)',
                        ),
                        onPressed: () async {
                          final slot = await ref
                              .read(appSettingsProvider.notifier)
                              .consumeDailyRewardedSlot();
                          if (slot <= 0) return;
                          final now = DateTime.now().millisecondsSinceEpoch;
                          final periodKey = _payload.mode == 'daily_mystery'
                              ? AppSettingsState.todayUtcDate()
                              : AppSettingsState.currentUtcWeekKey();
                          await ref
                              .read(databaseProvider)
                              .applyWalletTransaction(
                                profileId: 'local_default',
                                idempotencyKey:
                                    'double_bonus_${_payload.mode}_$periodKey',
                                delta: bonusAmt,
                                source: 'rewarded_ad_2x',
                                referenceId: _payload.mode,
                                nowEpochMs: now,
                              );
                          if (!ctx.mounted) return;
                          Navigator.of(ctx).pop();
                          if (mounted) context.safePop();
                        },
                      ),
                    ),
                  );
                },
              ),
            ],
            Builder(
              builder: (_) {
                final isSingleShotDone =
                    _payload.mode == 'daily_mystery' ||
                    _payload.mode == 'challenge_code' ||
                    _payload.mode == 'seasonal_folio' ||
                    (_payload.mode == 'final_enigma' &&
                        (_payload.codexSlot ?? 1) >= 3) ||
                    (_isTrial && (_payload.codexSlot ?? 1) >= 50) ||
                    (_isWeeklyGrand && (_payload.codexSlot ?? 1) >= 5);
                return SizedBox(
                  width: double.infinity,
                  child: FlorentineButton(
                    palette: p,
                    icon: isSingleShotDone
                        ? Icons.check_rounded
                        : Icons.arrow_forward_rounded,
                    label: isSingleShotDone
                        ? AppLocalizations.of(context)!.doneAndReturn
                        : AppLocalizations.of(context)!.nextExperiment,
                    onPressed: () async {
                      Navigator.of(ctx).pop();
                      if (isSingleShotDone) {
                        if (mounted) context.pop();
                      } else {
                        await _loadNextExperiment();
                      }
                    },
                  ),
                );
              },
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
                  AppLocalizations.of(context)!.backToHub,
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
    final puzzle = _payload.puzzle;

    final progressLabel = widget.sessionKind == PlaySessionKind.chronicle
        ? '${_payload.codexSlot ?? 1} / 50'
        : _payload.mode == 'final_enigma'
        ? 'ENIGMA · ${_payload.codexSlot ?? 1} / 3'
        : _isWeeklyGrand
        ? 'WEEKLY · ${_payload.codexSlot ?? 1} / 5'
        : _isTrial
        ? 'TRIAL · ${_payload.codexSlot ?? _episodeCounter} / 50'
        : _isZen
        ? 'ZEN · ${puzzle.tier.index <= 2 ? 'NOVICE' : (puzzle.tier.index <= 5 ? 'SCHOLAR' : 'MASTER')}'
        : _isEndless
        ? 'TIER ${toRoman(puzzle.tier.index + 1)} · STREAK $_sessionStreak'
        : _isMadness
        ? '${List.generate(3, (i) => i < _madnessLives ? '●' : '○').join(' ')}  ·  STREAK $_sessionStreak'
        : 'STREAK $_sessionStreak';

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
                      onTap: () => context.safePop(),
                      child: Text(
                        '<- ${AppLocalizations.of(context)!.actionLeave}',
                        style: TextStyle(
                          fontFamily: 'CormorantGaramond',
                          fontStyle: FontStyle.italic,
                          fontSize: 16,
                          color: p.inkSecondary,
                        ),
                      ),
                    ),
                    Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Text(
                          progressLabel,
                          style: Theme.of(context).textTheme.labelSmall
                              ?.copyWith(fontSize: 11.5, color: p.inkPrimary),
                        ),
                        Text(
                          '  ·  ${ref.watch(walletBalanceProvider).value ?? 0} Ins',
                          style: Theme.of(context).textTheme.labelSmall
                              ?.copyWith(fontSize: 11.5, color: p.inkSecondary),
                        ),
                      ],
                    ),
                  ],
                ),
                const SizedBox(height: 6),
                Builder(
                  builder: (_) {
                    final double? progressRatio =
                        widget.sessionKind == PlaySessionKind.chronicle
                        ? ((_payload.codexSlot ?? 1) / 50.0).clamp(0.0, 1.0)
                        : _payload.mode == 'final_enigma'
                        ? ((_payload.codexSlot ?? 1) / 3.0).clamp(0.0, 1.0)
                        : _isWeeklyGrand
                        ? ((_payload.codexSlot ?? 1) / 5.0).clamp(0.0, 1.0)
                        : _isTrial
                        ? ((_payload.codexSlot ?? _episodeCounter) / 50.0)
                              .clamp(0.0, 1.0)
                        : _payload.mode.startsWith('collector_folio_')
                        ? ((_payload.codexSlot ?? 1) / 5.0).clamp(0.0, 1.0)
                        : null;
                    if (progressRatio == null)
                      return const SizedBox(height: 10);
                    return Padding(
                      padding: const EdgeInsets.only(bottom: 10),
                      child: ClipRRect(
                        borderRadius: BorderRadius.circular(2),
                        child: Container(
                          height: 2.2,
                          color: p.borderHairline.withValues(alpha: 0.35),
                          alignment: Alignment.centerLeft,
                          child: AnimatedFractionallySizedBox(
                            duration: const Duration(milliseconds: 320),
                            curve: Curves.easeOutCubic,
                            widthFactor: progressRatio,
                            child: Container(color: p.accentSecondary),
                          ),
                        ),
                      ),
                    );
                  },
                ),
                AnimatedBuilder(
                  animation: _shakeController,
                  builder: (context, child) {
                    final t = _shakeController.value;
                    final dx = t > 0 && t < 1
                        ? math.sin(t * 3 * math.pi) * (1.0 - t) * 9.0
                        : 0.0;
                    return Transform.translate(
                      offset: Offset(dx, 0),
                      child: child,
                    );
                  },
                  child: Semantics(
                    label: 'Puzzle visual canvas for ${puzzle.primitive.name}',
                    child: Directionality(
                      textDirection: TextDirection.ltr,
                      child: Column(
                        children: [
                          SizedBox(
                            height: 148,
                            width: double.infinity,
                            child: AnimatedSwitcher(
                              duration: const Duration(milliseconds: 220),
                              child: RepaintBoundary(
                                key: ValueKey(puzzle.id),
                                child: AnimatedBuilder(
                                  animation: _ahaController,
                                  builder: (_, _) => CustomPaint(
                                    size: Size.infinite,
                                    painter: PrimitiveCanvasPainter(
                                      puzzle: puzzle,
                                      palette: p,
                                      selectedOptionIds:
                                          List<String>.unmodifiable(
                                            _selectedIds,
                                          ),
                                      pendingDoubleTapId: _pendingDoubleTapId,
                                      ahaProgress: _ahaController.value,
                                    ),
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
                            PuzzleCopy15.resolveHint(
                              puzzle,
                              settings.localeCode,
                              templateId: _payload.templateId,
                            ),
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
                const SizedBox(height: 10),
                Row(
                  children: [
                    if (!_hintVisible)
                      Expanded(
                        child: OutlinedButton.icon(
                          onPressed: _useHint,
                          icon: SvgPicture.asset(
                            'assets/ui/ui_hint.svg',
                            width: 17,
                            height: 17,
                            colorFilter: ColorFilter.mode(
                              p.inkPrimary,
                              BlendMode.srcIn,
                            ),
                          ),
                          label: Text(
                            settings.hasDailyFreeHintAvailable
                                ? AppLocalizations.of(context)!.freeHint
                                : (settings.hintTokens > 0
                                      ? '${AppLocalizations.of(context)!.playerHint} · ${settings.hintTokens}x'
                                      : '${AppLocalizations.of(context)!.playerHint} · ${InsightEconomyRules.hintCost}'),
                            overflow: TextOverflow.ellipsis,
                          ),
                        ),
                      ),
                    if (!_hintVisible) const SizedBox(width: 10),
                    Expanded(
                      child: OutlinedButton.icon(
                        onPressed: _useSkip,
                        icon: SvgPicture.asset(
                          'assets/ui/ui_skip.svg',
                          width: 17,
                          height: 17,
                          colorFilter: ColorFilter.mode(
                            p.inkPrimary,
                            BlendMode.srcIn,
                          ),
                        ),
                        label: Text(
                          'Skip · ${InsightEconomyRules.skipCost} Ins',
                          overflow: TextOverflow.ellipsis,
                        ),
                      ),
                    ),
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
