import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../core/audio/audio_controller.dart';
import '../../core/router/app_router.dart';
import '../../core/settings/app_settings.dart';
import '../../core/theme/app_theme.dart';
import '../../core/widgets/florentine_widgets.dart';
import '../../engine/sense_engine.dart';
import '../../l10n/app_localizations.dart';
import '../app_state/app_providers.dart';
import '../app_state/session_coordinator.dart';

/// Handcrafted offline Renaissance Curiosita facts unlocked upon Daily Sun completion.
const List<Map<String, String>> kDailyCuriosita = [
  {
    'title_en': 'Mirror Script of Milan',
    'title_id': 'Tulisan Cermin Milan',
    'en': 'Leonardo da Vinci wrote most of his personal notebooks from right to left in mirror script, keeping ink from smudging under his left hand.',
    'id': 'Leonardo da Vinci menulis sebagian besar catatan pribadinya dari kanan ke kiri secara terbalik agar tinta tidak tercoreng oleh tangan kirinya.',
  },
  {
    'title_en': 'The Golden Ratio (1.618)',
    'title_id': 'Rasio Emas (1,618)',
    'en': 'Known as the Divine Proportion in Luca Pacioli\'s 1509 treatise illustrated by Da Vinci, phi appears in spirals, pentagons, and Renaissance architecture.',
    'id': 'Dikenal sebagai Proporsi Ilahi dalam risalah Luca Pacioli (1509) yang diilustrasikan Da Vinci, rasio phi hadir pada spiral, pentagon, dan arsitektur Renaisans.',
  },
  {
    'title_en': 'Fibonacci\'s Liber Abaci',
    'title_id': 'Liber Abaci Fibonacci',
    'en': 'In 1202, Leonardo of Pisa introduced Hindu-Arabic numerals and his famous additive sequence to Europe, transforming commerce and mathematics.',
    'id': 'Pada 1202, Leonardo dari Pisa memperkenalkan angka Hindu-Arab dan deret penjumlahan terkenalnya ke Eropa, mengubah perdagangan dan matematika.',
  },
  {
    'title_en': 'Florentine Linear Perspective',
    'title_id': 'Perspektif Linear Firenze',
    'en': 'Filippo Brunelleschi demonstrated mathematical vanishing-point perspective in front of the Florence Baptistery around 1415 using a mirror and peephole.',
    'id': 'Filippo Brunelleschi membuktikan perspektif titik hilang matematis di depan Baptisterium Firenze sekitar 1415 memakai cermin dan lubang intip.',
  },
  {
    'title_en': 'The Vitruvian Circle & Square',
    'title_id': 'Lingkaran & Persegi Vitruvian',
    'en': 'Around 1490, Da Vinci harmonized the human figure simultaneously inside a circle and a square, echoing Roman architect Vitruvius\'s canon of proportions.',
    'id': 'Sekitar 1490, Da Vinci menyelaraskan figur manusia sekaligus di dalam lingkaran dan persegi, menggemakan kanon proporsi arsitek Romawi Vitruvius.',
  },
  {
    'title_en': 'Iron-Gall Ink Alchemy',
    'title_id': 'Alkimia Tinta Iron-Gall',
    'en': 'Renaissance manuscripts darkened over centuries because oak-gall tannins reacted slowly with iron sulfate and oxygen into warm sepia-brown.',
    'id': 'Manuskrip Renaisans menggelap melintasi abad karena tanin kayu ek bereaksi lambat dengan besi sulfat dan oksigen menjadi sepia hangat.',
  },
  {
    'title_en': 'Platonic Symmetry',
    'title_id': 'Simetri Bangun Plato',
    'en': 'Only five convex regular polyhedra exist in three-dimensional space — tetrahedron, cube, octahedron, dodecahedron, and icosahedron.',
    'id': 'Hanya ada lima polihedron beraturan cembung di ruang tiga dimensi — tetrahedron, kubus, oktahedron, dodekahedron, dan ikosahedron.',
  },
  {
    'title_en': 'Meshed Gear Parity',
    'title_id': 'Paritas Roda Gigi Bertaut',
    'en': 'In any linear chain of meshed gears, odd-numbered gears rotate identically while even-numbered gears reverse — a principle Da Vinci sketched in Codex Madrid.',
    'id': 'Dalam rantai lurus roda gigi bertaut, roda bernomor ganjil berputar searah sedangkan nomor genap berbalik — prinsip yang disketsa Da Vinci di Codex Madrid.',
  },
  {
    'title_en': 'Polyalphabetic Ciphers',
    'title_id': 'Sandi Polialfabetik',
    'en': 'Leon Battista Alberti invented the cipher disk in 1467, shifting alphabets dynamically to defeat simple frequency analysis.',
    'id': 'Leon Battista Alberti menciptakan cakram sandi pada 1467, menggeser alfabet secara dinamis untuk menembus analisis frekuensi sederhana.',
  },
  {
    'title_en': 'Archimedean Balance Law',
    'title_id': 'Hukum Keseimbangan Archimedes',
    'en': 'Two unequal weights balance when their distances from the fulcrum are inversely proportional to their masses.',
    'id': 'Dua beban tak sama akan seimbang ketika jaraknya dari titik tumpu berbanding terbalik dengan massanya.',
  },
];

Map<String, String> curiositaForToday() {
  final dayIndex = DateTime.now()
      .toUtc()
      .difference(DateTime.utc(2026, 1, 1))
      .inDays
      .abs();
  return kDailyCuriosita[dayIndex % kDailyCuriosita.length];
}

/// Solar Almanac — Daily Sun Calendar & Streak, Daily Curiosita, Weekly Grand Study,
/// and Silent Milestones (all 100% offline).
class SolarAlmanacScreen extends ConsumerStatefulWidget {
  const SolarAlmanacScreen({super.key});

  @override
  ConsumerState<SolarAlmanacScreen> createState() => _SolarAlmanacScreenState();
}

class _SolarAlmanacScreenState extends ConsumerState<SolarAlmanacScreen> {
  String? _claimNotice;

  Future<void> _launchDailySun() async {
    final repo = await ref.read(packRepositoryProvider.future);
    unawaited(ref.read(audioControllerProvider).playSfx('sfx_page_turn.wav'));
    final loader = SessionPuzzleLoader(
      engine: ref.read(senseEngineProvider),
      db: ref.read(databaseProvider),
      repo: repo,
      installSalt: ref.read(appSettingsProvider).installSalt,
    );
    final payload = loader.loadDailyOrWeekly(isWeekly: false);
    if (!mounted) return;
    await context.push(
      '/play',
      extra: {'sessionKind': PlaySessionKind.infinitum, 'payload': payload},
    );
  }

  Future<void> _launchWeeklyGrandStudy() async {
    unawaited(ref.read(audioControllerProvider).playSfx('sfx_page_turn.wav'));
    final engine = ref.read(senseEngineProvider);
    final weekKey = AppSettingsState.currentUtcWeekKey();
    final seed = ProceduralPuzzleGenerator.derivePersonalSeed(
      installSalt: 'weekly_grand_v1',
      mode: weekKey,
      episodeIndex: 1,
    );
    final generated = engine.proceduralGenerator.generate(
      seed: seed,
      tier: DifficultyTier.t2,
    );
    if (!mounted) return;
    await context.push(
      '/play',
      extra: {
        'sessionKind': PlaySessionKind.infinitum,
        'payload': ActiveExperimentPayload(
          puzzle: generated.puzzle,
          mode: 'weekly_grand',
          entryPath: 'weekly',
          codexSlot: 1,
          canonicalSignature: generated.canonicalSignature,
          templateId: generated.templateId,
        ),
      },
    );
  }

  Future<void> _launchSeasonalFolio() async {
    unawaited(ref.read(audioControllerProvider).playSfx('sfx_page_turn.wav'));
    final ev = AppSettingsState.currentSeasonalEvent();
    final engine = ref.read(senseEngineProvider);
    final seed = ProceduralPuzzleGenerator.derivePersonalSeed(
      installSalt: 'seasonal_folio_v1',
      mode: ev.id,
      episodeIndex: 1,
    );
    final generated = engine.proceduralGenerator.generate(
      seed: seed,
      tier: DifficultyTier.t6,
    );
    if (!mounted) return;
    await context.push(
      '/play',
      extra: {
        'sessionKind': PlaySessionKind.infinitum,
        'payload': ActiveExperimentPayload(
          puzzle: generated.puzzle,
          mode: 'seasonal_folio',
          entryPath: 'seasonal',
          canonicalSignature: generated.canonicalSignature,
          templateId: generated.templateId,
        ),
      },
    );
  }

  Future<void> _rescueStreakWithStoredCharge({required bool isId}) async {
    final used = await ref
        .read(appSettingsProvider.notifier)
        .consumeStreakShieldCharge();
    if (!used) return;
    unawaited(ref.read(audioControllerProvider).playSfx('sfx_correct.wav'));
    unawaited(
      ref.read(audioControllerProvider).vibrate(DvsHapticPattern.waxStamp),
    );
    if (!mounted) return;
    setState(() {
      _claimNotice = isId
          ? 'Streak Shield dari cadangan digunakan! Rangkaian hari kemarin telah diselamatkan.'
          : 'Stored Streak Shield activated! Yesterday\'s missed day has been restored.';
    });
  }

  Future<void> _rescueStreakWithShield({
    required bool viaInsight,
    required bool isId,
  }) async {
    final now = DateTime.now().millisecondsSinceEpoch;
    final yesterday = DateTime.now()
        .toUtc()
        .subtract(const Duration(days: 1))
        .toIso8601String()
        .substring(0, 10);
    if (viaInsight) {
      final balance = ref.read(walletBalanceProvider).value ?? 0;
      if (balance < 25) {
        setState(() {
          _claimNotice = isId
              ? 'Butuh 25 Insight untuk Streak Shield (Saldo: $balance).'
              : 'Need 25 Insight for Streak Shield (Balance: $balance).';
        });
        return;
      }
      try {
        await ref
            .read(databaseProvider)
            .applyWalletTransaction(
              profileId: 'local_default',
              idempotencyKey: 'streak_shield_$yesterday',
              delta: -25,
              source: 'streak_shield',
              referenceId: yesterday,
              nowEpochMs: now,
            );
      } on StateError {
        return;
      }
    }
    await ref.read(appSettingsProvider.notifier).activateStreakShield();
    unawaited(ref.read(audioControllerProvider).playSfx('sfx_correct.wav'));
    if (!mounted) return;
    setState(() {
      _claimNotice = isId
          ? 'Streak Shield aktif! Rangkaian hari kemarin telah diselamatkan.'
          : 'Streak Shield active! Yesterday\'s missed day has been restored.';
    });
  }

  Future<void> _claimMilestone({
    required String id,
    required int reward,
    required String title,
    required bool isId,
  }) async {
    final now = DateTime.now().millisecondsSinceEpoch;
    await ref
        .read(databaseProvider)
        .applyWalletTransaction(
          profileId: 'local_default',
          idempotencyKey: 'milestone_$id',
          delta: reward,
          source: 'silent_milestone',
          referenceId: id,
          nowEpochMs: now,
        );
    await ref.read(appSettingsProvider.notifier).markMilestoneClaimed(id);
    unawaited(ref.read(audioControllerProvider).playSfx('sfx_correct.wav'));
    if (!mounted) return;
    setState(() {
      _claimNotice = isId
          ? '$title diklaim (+$reward Insight).'
          : '$title claimed (+$reward Insight).';
    });
  }

  @override
  Widget build(BuildContext context) {
    final settings = ref.watch(appSettingsProvider);
    final p = DvsPalette.of(settings.themeMode);
    final isId = settings.localeCode == 'id';
    final dossier = ref.watch(mindDossierProvider).value;
    final totalStorySolves = dossier?.totalStorySolves ?? 0;

    final today = DateTime.now().toUtc();
    final streak = settings.currentDailyStreak;
    final solvedToday = settings.isDailySunSolvedToday;
    final curiosita = curiositaForToday();

    final last28Days = List.generate(28, (i) {
      final d = today.subtract(Duration(days: 27 - i));
      final key = d.toIso8601String().substring(0, 10);
      return (
        day: d.day,
        key: key,
        done:
            settings.dailyCompletedDatesUtc.contains(key) ||
            settings.shieldedDatesUtc.contains(key),
        isToday: i == 27,
      );
    });
    final seasonalEvent = AppSettingsState.currentSeasonalEvent();

    final milestones = [
      (
        id: 'streak_7',
        title: isId ? 'Surya 7 Hari Berturut-turut' : '7-Day Solar Streak',
        progress: '${streak.clamp(0, 7)} / 7',
        ready: streak >= 7,
        reward: 15,
      ),
      (
        id: 'streak_14',
        title: isId ? 'Surya 14 Hari Berturut-turut' : '14-Day Solar Streak',
        progress: '${streak.clamp(0, 14)} / 14',
        ready: streak >= 14,
        reward: 25,
      ),
      (
        id: 'perfect_10',
        title: isId
            ? '10x Tepat Percobaan Pertama'
            : '10 First-Try Solves in a Row',
        progress: '${settings.perfectSolveStreak.clamp(0, 10)} / 10',
        ready: settings.perfectSolveStreak >= 10,
        reward: 10,
      ),
      (
        id: 'madness_10',
        title: isId ? 'Streak 10 di Brain Madness' : 'Brain Madness Streak 10',
        progress: '${settings.bestMadnessStreak.clamp(0, 10)} / 10',
        ready: settings.bestMadnessStreak >= 10,
        reward: 15,
      ),
      (
        id: 'chronicle_25',
        title: isId
            ? 'Perintis Chronicle (25 Soal)'
            : 'Chronicle Pioneer (25 Studies)',
        progress: '${totalStorySolves.clamp(0, 25)} / 25',
        ready: totalStorySolves >= 25,
        reward: 15,
      ),
    ];

    return Scaffold(
      body: ParchmentBackdrop(
        mode: settings.themeMode,
        child: SafeArea(
          child: Padding(
            padding: const EdgeInsets.fromLTRB(24, 18, 24, 16),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    TouchLink(
                      onTap: () => context.safePop(),
                      child: Text(
                        '<- ${AppLocalizations.of(context)!.navAtelier}',
                        style: TextStyle(
                          fontFamily: 'CormorantGaramond',
                          fontStyle: FontStyle.italic,
                          fontSize: 16,
                          color: p.inkSecondary,
                        ),
                      ),
                    ),
                    Text(
                      isId ? 'STREAK: $streak HARI' : 'STREAK: $streak DAYS',
                      style: Theme.of(context).textTheme.labelSmall
                          ?.copyWith(color: p.accentSecondary),
                    ),
                  ],
                ),
                const SizedBox(height: 6),
                Text(
                  AppLocalizations.of(context)!.almanacTitle,
                  style: Theme.of(context).textTheme.headlineMedium,
                ),
                const SizedBox(height: 2),
                Text(
                  isId
                      ? 'Ritual harian, wawasan Renaisans, studi mingguan, dan tonggak sunyi.'
                      : 'Daily ritual, Renaissance curiosita, weekly grand study, and silent milestones.',
                  style: TextStyle(
                    fontFamily: 'CormorantGaramond',
                    fontStyle: FontStyle.italic,
                    fontSize: 14.5,
                    color: p.inkSecondary,
                  ),
                ),
                const SizedBox(height: 12),
                Expanded(
                  child: FadeScrollEdge(
                    child: ListView(
                      padding: const EdgeInsets.only(bottom: 24),
                      children: [
                        // 1. 28-Day Solar Calendar & Daily Sun CTA
                        ManuscriptCard(
                          palette: p,
                          padding: const EdgeInsets.all(16),
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Row(
                                mainAxisAlignment:
                                    MainAxisAlignment.spaceBetween,
                                children: [
                                  Text(
                                    'DAILY SUN · 28 DAYS',
                                    style: Theme.of(context)
                                        .textTheme
                                        .labelSmall,
                                  ),
                                  Text(
                                    solvedToday
                                        ? (isId
                                              ? 'Selesai Hari Ini'
                                              : 'Solved Today')
                                        : (isId
                                              ? 'Siap Dimainkan'
                                              : 'Ready Today'),
                                    style: TextStyle(
                                      fontFamily: 'CormorantGaramond',
                                      fontStyle: FontStyle.italic,
                                      fontSize: 13.5,
                                      color: solvedToday
                                          ? p.stateCorrect
                                          : p.accentSecondary,
                                    ),
                                  ),
                                ],
                              ),
                              const SizedBox(height: 12),
                              GridView.builder(
                                shrinkWrap: true,
                                physics: const NeverScrollableScrollPhysics(),
                                itemCount: last28Days.length,
                                gridDelegate:
                                    const SliverGridDelegateWithFixedCrossAxisCount(
                                      crossAxisCount: 7,
                                      mainAxisSpacing: 6,
                                      crossAxisSpacing: 6,
                                    ),
                                itemBuilder: (_, i) {
                                  final item = last28Days[i];
                                  return Container(
                                    alignment: Alignment.center,
                                    decoration: BoxDecoration(
                                      shape: BoxShape.circle,
                                      color: item.done
                                          ? p.accentSecondary.withValues(
                                              alpha: 0.24,
                                            )
                                          : Colors.transparent,
                                      border: Border.all(
                                        color: item.isToday
                                            ? p.accentPrimary
                                            : (item.done
                                                  ? p.accentSecondary
                                                  : p.borderHairline.withValues(
                                                      alpha: 0.45,
                                                    )),
                                        width: item.isToday ? 1.5 : 0.8,
                                      ),
                                    ),
                                    child: Text(
                                      '${item.day}',
                                      style: TextStyle(
                                        fontFamily: 'CormorantGaramond',
                                        fontWeight: item.done || item.isToday
                                            ? FontWeight.w700
                                            : FontWeight.w400,
                                        fontSize: 13,
                                        color: item.done
                                            ? p.inkPrimary
                                            : p.inkSecondary,
                                      ),
                                    ),
                                  );
                                },
                              ),
                              const SizedBox(height: 14),
                              SizedBox(
                                width: double.infinity,
                                child: FlorentineButton(
                                  palette: p,
                                  label: solvedToday
                                      ? (isId
                                            ? 'Ulangi Daily Sun Hari Ini ->'
                                            : 'Replay Today\'s Daily Sun ->')
                                      : (isId
                                            ? 'Mulai Daily Sun Hari Ini ->'
                                            : 'Begin Today\'s Daily Sun ->'),
                                  onPressed: _launchDailySun,
                                ),
                              ),
                              if (settings.canUseStreakShield) ...[
                                const SizedBox(height: 12),
                                Container(
                                  padding: const EdgeInsets.all(12),
                                  decoration: BoxDecoration(
                                    borderRadius: BorderRadius.circular(10),
                                    border: Border.all(
                                      color: p.accentPrimary.withValues(
                                        alpha: 0.55,
                                      ),
                                    ),
                                    color: p.accentPrimary.withValues(
                                      alpha: 0.08,
                                    ),
                                  ),
                                  child: Column(
                                    crossAxisAlignment:
                                        CrossAxisAlignment.start,
                                    children: [
                                      Text(
                                        'STREAK SHIELD',
                                        style: Theme.of(context)
                                            .textTheme
                                            .labelSmall
                                            ?.copyWith(color: p.accentPrimary),
                                      ),
                                      const SizedBox(height: 4),
                                      Text(
                                        isId
                                            ? 'Anda melewatkan kemarin. Lindungi streak Anda sekarang:'
                                            : 'You missed yesterday. Protect your streak now:',
                                        style: TextStyle(
                                          fontFamily: 'CormorantGaramond',
                                          fontStyle: FontStyle.italic,
                                          fontSize: 14.5,
                                          color: p.inkPrimary,
                                        ),
                                      ),
                                      const SizedBox(height: 8),
                                      if (settings.streakShieldCharges > 0) ...[
                                        SizedBox(
                                          width: double.infinity,
                                          child: FlorentineButton(
                                            palette: p,
                                            label: isId
                                                ? 'Pakai Streak Shield (${settings.streakShieldCharges} tersisa)'
                                                : 'Use Stored Shield (${settings.streakShieldCharges} left)',
                                            onPressed: () =>
                                                _rescueStreakWithStoredCharge(
                                                  isId: isId,
                                                ),
                                          ),
                                        ),
                                        const SizedBox(height: 8),
                                      ],
                                      Row(
                                        children: [
                                          Expanded(
                                            child: OutlinedButton(
                                              onPressed: () =>
                                                  _rescueStreakWithShield(
                                                    viaInsight: true,
                                                    isId: isId,
                                                  ),
                                              child: Text(
                                                isId
                                                    ? '25 Insight'
                                                    : '25 Insight',
                                              ),
                                            ),
                                          ),
                                          const SizedBox(width: 8),
                                          Expanded(
                                            child: OutlinedButton(
                                              onPressed: () =>
                                                  _rescueStreakWithShield(
                                                    viaInsight: false,
                                                    isId: isId,
                                                  ),
                                              child: Text(
                                                isId
                                                    ? 'Tonton Iklan'
                                                    : 'Watch Ad',
                                              ),
                                            ),
                                          ),
                                        ],
                                      ),
                                    ],
                                  ),
                                ),
                              ] else if (settings.streakShieldCharges > 0) ...[
                                const SizedBox(height: 10),
                                Row(
                                  children: [
                                    Icon(
                                      Icons.shield_outlined,
                                      size: 14,
                                      color: p.accentPrimary,
                                    ),
                                    const SizedBox(width: 6),
                                    Text(
                                      isId
                                          ? 'Cadangan Solar Streak Shield: ${settings.streakShieldCharges}x siap pakai'
                                          : 'Stored Solar Streak Shields: ${settings.streakShieldCharges}x ready',
                                      style: TextStyle(
                                        fontFamily: 'CormorantGaramond',
                                        fontStyle: FontStyle.italic,
                                        fontSize: 13.5,
                                        color: p.inkSecondary,
                                      ),
                                    ),
                                  ],
                                ),
                              ],
                            ],
                          ),
                        ),
                        const SizedBox(height: 14),

                        // 1B. Seasonal Florentine Folio (Equinox / Solstice Offline Event)
                        ManuscriptCard(
                          palette: p,
                          padding: const EdgeInsets.all(16),
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Row(
                                mainAxisAlignment:
                                    MainAxisAlignment.spaceBetween,
                                children: [
                                  Text(
                                    'SEASONAL FOLIO',
                                    style: Theme.of(context)
                                        .textTheme
                                        .labelSmall
                                        ?.copyWith(color: p.accentSecondary),
                                  ),
                                  Text(
                                    settings.isCurrentSeasonalClaimed
                                        ? (isId ? 'Segel Diraih' : 'Sealed')
                                        : (isId ? 'Aktif' : 'Active'),
                                    style: TextStyle(
                                      fontFamily: 'CormorantGaramond',
                                      fontStyle: FontStyle.italic,
                                      fontSize: 13.5,
                                      color: settings.isCurrentSeasonalClaimed
                                          ? p.stateCorrect
                                          : p.accentPrimary,
                                    ),
                                  ),
                                ],
                              ),
                              const SizedBox(height: 4),
                              Text(
                                isId
                                    ? seasonalEvent.titleId
                                    : seasonalEvent.titleEn,
                                style: TextStyle(
                                  fontFamily: 'CormorantGaramond',
                                  fontWeight: FontWeight.w700,
                                  fontSize: 19,
                                  color: p.inkPrimary,
                                ),
                              ),
                              const SizedBox(height: 2),
                              Text(
                                isId
                                    ? seasonalEvent.subtitleId
                                    : seasonalEvent.subtitleEn,
                                style: TextStyle(
                                  fontFamily: 'CormorantGaramond',
                                  fontStyle: FontStyle.italic,
                                  fontSize: 14.5,
                                  color: p.inkSecondary,
                                ),
                              ),
                              const SizedBox(height: 10),
                              SizedBox(
                                width: double.infinity,
                                child: OutlinedButton(
                                  onPressed: _launchSeasonalFolio,
                                  child: Text(
                                    isId
                                        ? 'Buka Studi Musiman ->'
                                        : 'Enter Seasonal Study ->',
                                  ),
                                ),
                              ),
                            ],
                          ),
                        ),
                        const SizedBox(height: 14),

                        // 2. Daily Curiosita
                        ManuscriptCard(
                          palette: p,
                          padding: const EdgeInsets.all(16),
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                'DAILY CURIOSITA',
                                style: Theme.of(context).textTheme.labelSmall,
                              ),
                              const SizedBox(height: 6),
                              if (solvedToday) ...[
                                Text(
                                  isId
                                      ? curiosita['title_id']!
                                      : curiosita['title_en']!,
                                  style: TextStyle(
                                    fontFamily: 'CormorantGaramond',
                                    fontWeight: FontWeight.w700,
                                    fontSize: 18,
                                    color: p.inkPrimary,
                                  ),
                                ),
                                const SizedBox(height: 4),
                                Text(
                                  isId ? curiosita['id']! : curiosita['en']!,
                                  style: TextStyle(
                                    fontFamily: 'CormorantGaramond',
                                    fontStyle: FontStyle.italic,
                                    fontSize: 15,
                                    height: 1.45,
                                    color: p.inkSecondary,
                                  ),
                                ),
                              ] else
                                Text(
                                  isId
                                      ? 'Selesaikan Daily Sun hari ini untuk membuka wawasan Renaisans harian.'
                                      : 'Solve today\'s Daily Sun to reveal today\'s Renaissance Curiosita.',
                                  style: TextStyle(
                                    fontFamily: 'CormorantGaramond',
                                    fontStyle: FontStyle.italic,
                                    fontSize: 14.5,
                                    color: p.inkSecondary,
                                  ),
                                ),
                            ],
                          ),
                        ),
                        const SizedBox(height: 14),

                        // 3. Weekly Grand Study (5 studies -> +20 Insight)
                        ManuscriptCard(
                          palette: p,
                          padding: const EdgeInsets.all(16),
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Row(
                                mainAxisAlignment:
                                    MainAxisAlignment.spaceBetween,
                                children: [
                                  Text(
                                    'WEEKLY GRAND STUDY · ${AppSettingsState.currentUtcWeekKey()}',
                                    style: Theme.of(context)
                                        .textTheme
                                        .labelSmall,
                                  ),
                                  Text(
                                    settings.isWeeklyClaimedThisWeek
                                        ? (isId ? 'Tuntas' : 'Claimed')
                                        : '+20 Insight',
                                    style: TextStyle(
                                      fontFamily: 'CormorantGaramond',
                                      fontStyle: FontStyle.italic,
                                      fontSize: 14,
                                      color: settings.isWeeklyClaimedThisWeek
                                          ? p.stateCorrect
                                          : p.accentSecondary,
                                    ),
                                  ),
                                ],
                              ),
                              const SizedBox(height: 6),
                              Text(
                                isId
                                    ? 'Rangkaian 5 eksperimen mingguan (T2 -> T6). Tuntaskan 5/5 untuk hadiah mingguan +20 Insight.'
                                    : 'A 5-study weekly chain (T2 -> T6). Complete all 5 for the +20 Insight weekly grant.',
                                style: TextStyle(
                                  fontFamily: 'CormorantGaramond',
                                  fontSize: 15,
                                  color: p.inkPrimary,
                                ),
                              ),
                              const SizedBox(height: 10),
                              TouchLink(
                                onTap: _launchWeeklyGrandStudy,
                                child: Text(
                                  isId
                                      ? 'Mulai Studi Mingguan (5 Soal) ->'
                                      : 'Begin Weekly Study (5 Studies) ->',
                                  style: TextStyle(
                                    fontFamily: 'CormorantGaramond',
                                    fontStyle: FontStyle.italic,
                                    fontSize: 16,
                                    color: p.accentSecondary,
                                  ),
                                ),
                              ),
                            ],
                          ),
                        ),
                        const SizedBox(height: 18),

                        // 4. Silent Milestones
                        Text(
                          isId ? 'TONGGAK SUNYI' : 'SILENT MILESTONES',
                          style: Theme.of(context).textTheme.labelSmall,
                        ),
                        if (_claimNotice != null) ...[
                          const SizedBox(height: 4),
                          Text(
                            _claimNotice!,
                            style: TextStyle(
                              fontFamily: 'CormorantGaramond',
                              fontStyle: FontStyle.italic,
                              fontSize: 14,
                              color: p.stateCorrect,
                            ),
                          ),
                        ],
                        const SizedBox(height: 6),
                        for (final m in milestones)
                          Container(
                            padding: const EdgeInsets.symmetric(vertical: 11),
                            decoration: BoxDecoration(
                              border: Border(
                                bottom: BorderSide(
                                  color: p.borderHairline.withValues(
                                    alpha: 0.55,
                                  ),
                                  width: 0.65,
                                ),
                              ),
                            ),
                            child: Row(
                              children: [
                                Expanded(
                                  child: Column(
                                    crossAxisAlignment:
                                        CrossAxisAlignment.start,
                                    children: [
                                      Text(
                                        m.title,
                                        style: TextStyle(
                                          fontFamily: 'CormorantGaramond',
                                          fontWeight: FontWeight.w600,
                                          fontSize: 16.5,
                                          color: p.inkPrimary,
                                        ),
                                      ),
                                      Text(
                                        '${m.progress} · +${m.reward} Insight',
                                        style: TextStyle(
                                          fontFamily: 'CormorantGaramond',
                                          fontStyle: FontStyle.italic,
                                          fontSize: 13.5,
                                          color: p.inkSecondary,
                                        ),
                                      ),
                                    ],
                                  ),
                                ),
                                if (settings.claimedMilestones.contains(m.id))
                                  Text(
                                    isId ? 'Selesai' : 'Claimed',
                                    style: TextStyle(
                                      fontFamily: 'CormorantGaramond',
                                      fontStyle: FontStyle.italic,
                                      fontSize: 14.5,
                                      color: p.stateCorrect,
                                    ),
                                  )
                                else if (m.ready)
                                  TouchLink(
                                    onTap: () => _claimMilestone(
                                      id: m.id,
                                      reward: m.reward,
                                      title: m.title,
                                      isId: isId,
                                    ),
                                    child: Text(
                                      isId ? 'Klaim ->' : 'Claim ->',
                                      style: TextStyle(
                                        fontFamily: 'CormorantGaramond',
                                        fontStyle: FontStyle.italic,
                                        fontWeight: FontWeight.w600,
                                        fontSize: 15.5,
                                        color: p.accentSecondary,
                                      ),
                                    ),
                                  )
                                else
                                  Text(
                                    isId ? 'Berjalan' : 'In Progress',
                                    style: TextStyle(
                                      fontFamily: 'CormorantGaramond',
                                      fontStyle: FontStyle.italic,
                                      fontSize: 13.5,
                                      color: p.inkSecondary,
                                    ),
                                  ),
                              ],
                            ),
                          ),
                      ],
                    ),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
