import 'dart:math' as math;
import 'dart:ui' as ui;

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../theme/app_theme.dart';

class AppSettingsState {
  static const Set<AppThemeMode> defaultOwnedThemes = {
    AppThemeMode.renaissance,
    AppThemeMode.nocturne,
    AppThemeMode.monochrome,
  };

  final AppThemeMode themeMode;
  final String localeCode;
  final bool bgmEnabled;
  final bool sfxEnabled;
  final bool hapticsEnabled;
  final bool ftueCompleted;
  final String installSalt;
  final Set<AppThemeMode> ownedThemes;
  final bool collectorOwned;
  final bool silenceOwned;
  final bool portraitOwned;
  final bool starterOwned;
  final int adFreeUntilEpochMs;
  final int portraitIssuedSolves;
  final String? lastFreeHintDateUtc;
  final Set<String> dailyCompletedDatesUtc;
  final Set<String> claimedWeeklyKeys;
  final Set<String> claimedMilestones;
  final int perfectSolveStreak;
  final int bestMadnessStreak;
  final String? rewardedDateUtc;
  final int rewardedClaimedCount;

  const AppSettingsState({
    this.themeMode = AppThemeMode.renaissance,
    this.localeCode = 'en',
    this.bgmEnabled = true,
    this.sfxEnabled = true,
    this.hapticsEnabled = true,
    this.ftueCompleted = false,
    this.installSalt = 'local_default_salt',
    this.ownedThemes = defaultOwnedThemes,
    this.collectorOwned = false,
    this.silenceOwned = false,
    this.portraitOwned = false,
    this.starterOwned = false,
    this.adFreeUntilEpochMs = 0,
    this.portraitIssuedSolves = 0,
    this.lastFreeHintDateUtc,
    this.dailyCompletedDatesUtc = const {},
    this.claimedWeeklyKeys = const {},
    this.claimedMilestones = const {},
    this.perfectSolveStreak = 0,
    this.bestMadnessStreak = 0,
    this.rewardedDateUtc,
    this.rewardedClaimedCount = 0,
  });

  int get rewardedRemainingToday {
    if (rewardedDateUtc != todayUtcDate()) return 5;
    return (5 - rewardedClaimedCount).clamp(0, 5);
  }

  static String todayUtcDate() =>
      DateTime.now().toUtc().toIso8601String().substring(0, 10);

  static String currentUtcWeekKey() {
    final now = DateTime.now().toUtc();
    final dayOfYear = now.difference(DateTime.utc(now.year, 1, 1)).inDays;
    final week = (dayOfYear ~/ 7) + 1;
    return '${now.year}-W${week.toString().padLeft(2, '0')}';
  }

  bool get isDailySunSolvedToday =>
      dailyCompletedDatesUtc.contains(todayUtcDate());

  bool get isWeeklyClaimedThisWeek =>
      claimedWeeklyKeys.contains(currentUtcWeekKey());

  int get currentDailyStreak {
    if (dailyCompletedDatesUtc.isEmpty) return 0;
    var streak = 0;
    var cursor = DateTime.now().toUtc();
    String fmt(DateTime d) => d.toIso8601String().substring(0, 10);
    if (!dailyCompletedDatesUtc.contains(fmt(cursor))) {
      cursor = cursor.subtract(const Duration(days: 1));
    }
    while (dailyCompletedDatesUtc.contains(fmt(cursor))) {
      streak++;
      cursor = cursor.subtract(const Duration(days: 1));
    }
    return streak;
  }

  bool get hasDailyFreeHintAvailable => lastFreeHintDateUtc != todayUtcDate();

  bool get isAdFreeActive =>
      silenceOwned ||
      collectorOwned ||
      DateTime.now().millisecondsSinceEpoch < adFreeUntilEpochMs;

  AppSettingsState copyWith({
    AppThemeMode? themeMode,
    String? localeCode,
    bool? bgmEnabled,
    bool? sfxEnabled,
    bool? hapticsEnabled,
    bool? ftueCompleted,
    String? installSalt,
    Set<AppThemeMode>? ownedThemes,
    bool? collectorOwned,
    bool? silenceOwned,
    bool? portraitOwned,
    bool? starterOwned,
    int? adFreeUntilEpochMs,
    int? portraitIssuedSolves,
    String? lastFreeHintDateUtc,
    Set<String>? dailyCompletedDatesUtc,
    Set<String>? claimedWeeklyKeys,
    Set<String>? claimedMilestones,
    int? perfectSolveStreak,
    int? bestMadnessStreak,
    String? rewardedDateUtc,
    int? rewardedClaimedCount,
  }) {
    return AppSettingsState(
      themeMode: themeMode ?? this.themeMode,
      localeCode: localeCode ?? this.localeCode,
      bgmEnabled: bgmEnabled ?? this.bgmEnabled,
      sfxEnabled: sfxEnabled ?? this.sfxEnabled,
      hapticsEnabled: hapticsEnabled ?? this.hapticsEnabled,
      ftueCompleted: ftueCompleted ?? this.ftueCompleted,
      installSalt: installSalt ?? this.installSalt,
      ownedThemes: ownedThemes ?? this.ownedThemes,
      collectorOwned: collectorOwned ?? this.collectorOwned,
      silenceOwned: silenceOwned ?? this.silenceOwned,
      portraitOwned: portraitOwned ?? this.portraitOwned,
      starterOwned: starterOwned ?? this.starterOwned,
      adFreeUntilEpochMs: adFreeUntilEpochMs ?? this.adFreeUntilEpochMs,
      portraitIssuedSolves: portraitIssuedSolves ?? this.portraitIssuedSolves,
      lastFreeHintDateUtc: lastFreeHintDateUtc ?? this.lastFreeHintDateUtc,
      dailyCompletedDatesUtc:
          dailyCompletedDatesUtc ?? this.dailyCompletedDatesUtc,
      claimedWeeklyKeys: claimedWeeklyKeys ?? this.claimedWeeklyKeys,
      claimedMilestones: claimedMilestones ?? this.claimedMilestones,
      perfectSolveStreak: perfectSolveStreak ?? this.perfectSolveStreak,
      bestMadnessStreak: bestMadnessStreak ?? this.bestMadnessStreak,
      rewardedDateUtc: rewardedDateUtc ?? this.rewardedDateUtc,
      rewardedClaimedCount: rewardedClaimedCount ?? this.rewardedClaimedCount,
    );
  }
}

class AppSettingsNotifier extends Notifier<AppSettingsState> {
  static const _kTheme = 'dvs_theme';
  static const _kLocale = 'dvs_locale';
  static const _kBgm = 'dvs_bgm';
  static const _kSfx = 'dvs_sfx';
  static const _kHaptics = 'dvs_haptics';
  static const _kFtue = 'dvs_ftue';
  static const _kInstallSalt = 'dvs_install_salt';
  static const _kOwnedThemes = 'dvs_owned_themes';
  static const _kCollector = 'dvs_collector_owned';
  static const _kSilence = 'dvs_silence_owned';
  static const _kPortrait = 'dvs_portrait_owned';
  static const _kStarter = 'dvs_starter_owned';
  static const _kAdFreeUntil = 'dvs_ad_free_until_ms';
  static const _kPortraitIssuedSolves = 'dvs_portrait_issued_solves';
  static const _kLastFreeHintDate = 'dvs_last_free_hint_date_utc';
  static const _kDailyDates = 'dvs_daily_completed_dates_utc';
  static const _kWeeklyKeys = 'dvs_claimed_weekly_keys';
  static const _kMilestones = 'dvs_claimed_milestones';
  static const _kPerfectStreak = 'dvs_perfect_solve_streak';
  static const _kBestMadness = 'dvs_best_madness_streak';
  static const _kRewardedDate = 'dvs_rewarded_date_utc';
  static const _kRewardedCount = 'dvs_rewarded_count';

  String _generateInstallSalt() {
    final rng = math.Random.secure();
    final parts = List.generate(
      4,
      (_) => rng.nextInt(0x7fffffff).toRadixString(36),
    );
    return 'dvs_${parts.join('_')}';
  }

  @override
  AppSettingsState build() {
    _loadFromPrefs();
    return const AppSettingsState();
  }

  Future<void> _loadFromPrefs() async {
    try {
      final prefs = await SharedPreferences.getInstance();
      var salt = prefs.getString(_kInstallSalt);
      if (salt == null || salt.isEmpty) {
        salt = _generateInstallSalt();
        await prefs.setString(_kInstallSalt, salt);
      }
      final themeName = prefs.getString(_kTheme);
      final mode = AppThemeMode.values.firstWhere(
        (m) => m.name == themeName,
        orElse: () => AppThemeMode.renaissance,
      );
      final savedOwned = prefs.getStringList(_kOwnedThemes) ?? const <String>[];
      final owned = {...AppSettingsState.defaultOwnedThemes};
      for (final name in savedOwned) {
        for (final m in AppThemeMode.values) {
          if (m.name == name) owned.add(m);
        }
      }
      final savedLocale = prefs.getString(_kLocale);
      final deviceLang = ui.PlatformDispatcher.instance.locale.languageCode;
      final resolvedLocale = savedLocale ?? (deviceLang == 'id' ? 'id' : 'en');
      state = AppSettingsState(
        themeMode: mode,
        localeCode: resolvedLocale,
        bgmEnabled: prefs.getBool(_kBgm) ?? true,
        sfxEnabled: prefs.getBool(_kSfx) ?? true,
        hapticsEnabled: prefs.getBool(_kHaptics) ?? true,
        ftueCompleted: prefs.getBool(_kFtue) ?? false,
        installSalt: salt,
        ownedThemes: owned,
        collectorOwned: prefs.getBool(_kCollector) ?? false,
        silenceOwned: prefs.getBool(_kSilence) ?? false,
        portraitOwned: prefs.getBool(_kPortrait) ?? false,
        starterOwned: prefs.getBool(_kStarter) ?? false,
        adFreeUntilEpochMs: prefs.getInt(_kAdFreeUntil) ?? 0,
        portraitIssuedSolves: prefs.getInt(_kPortraitIssuedSolves) ?? 0,
        lastFreeHintDateUtc: prefs.getString(_kLastFreeHintDate),
        dailyCompletedDatesUtc:
            (prefs.getStringList(_kDailyDates) ?? const <String>[]).toSet(),
        claimedWeeklyKeys:
            (prefs.getStringList(_kWeeklyKeys) ?? const <String>[]).toSet(),
        claimedMilestones:
            (prefs.getStringList(_kMilestones) ?? const <String>[]).toSet(),
        perfectSolveStreak: prefs.getInt(_kPerfectStreak) ?? 0,
        bestMadnessStreak: prefs.getInt(_kBestMadness) ?? 0,
        rewardedDateUtc: prefs.getString(_kRewardedDate),
        rewardedClaimedCount: prefs.getInt(_kRewardedCount) ?? 0,
      );
    } catch (_) {
      // Safe fallback in headless unit tests
    }
  }

  Future<void> setTheme(AppThemeMode mode) async {
    state = state.copyWith(themeMode: mode);
    try {
      final prefs = await SharedPreferences.getInstance();
      await prefs.setString(_kTheme, mode.name);
    } catch (_) {}
  }

  Future<void> unlockTheme(AppThemeMode mode) async {
    final nextOwned = {...state.ownedThemes, mode};
    state = state.copyWith(ownedThemes: nextOwned, themeMode: mode);
    try {
      final prefs = await SharedPreferences.getInstance();
      await prefs.setStringList(
        _kOwnedThemes,
        nextOwned.map((m) => m.name).toList(),
      );
      await prefs.setString(_kTheme, mode.name);
    } catch (_) {}
  }

  Future<void> consumeDailyFreeHint() async {
    final today = AppSettingsState.todayUtcDate();
    state = state.copyWith(lastFreeHintDateUtc: today);
    try {
      final prefs = await SharedPreferences.getInstance();
      await prefs.setString(_kLastFreeHintDate, today);
    } catch (_) {}
  }

  Future<void> resetGameplayProgress() async {
    final freshSalt = _generateInstallSalt();
    state = AppSettingsState(
      themeMode: state.themeMode,
      localeCode: state.localeCode,
      bgmEnabled: state.bgmEnabled,
      sfxEnabled: state.sfxEnabled,
      hapticsEnabled: state.hapticsEnabled,
      ftueCompleted: false,
      installSalt: freshSalt,
      ownedThemes: state.ownedThemes,
      collectorOwned: state.collectorOwned,
      silenceOwned: state.silenceOwned,
      portraitOwned: state.portraitOwned,
      starterOwned: state.starterOwned,
      adFreeUntilEpochMs: state.adFreeUntilEpochMs,
    );
    try {
      final prefs = await SharedPreferences.getInstance();
      await prefs.setBool(_kFtue, false);
      await prefs.setString(_kInstallSalt, freshSalt);
      await prefs.remove(_kLastFreeHintDate);
      await prefs.remove(_kDailyDates);
      await prefs.remove(_kWeeklyKeys);
      await prefs.remove(_kMilestones);
      await prefs.remove(_kPerfectStreak);
      await prefs.remove(_kBestMadness);
      await prefs.remove(_kPortraitIssuedSolves);
      await prefs.remove(_kRewardedDate);
      await prefs.remove(_kRewardedCount);
    } catch (_) {}
  }

  Future<void> markDailySunCompleted() async {
    final today = AppSettingsState.todayUtcDate();
    if (state.dailyCompletedDatesUtc.contains(today)) return;
    final next = {...state.dailyCompletedDatesUtc, today};
    state = state.copyWith(dailyCompletedDatesUtc: next);
    try {
      final prefs = await SharedPreferences.getInstance();
      await prefs.setStringList(_kDailyDates, next.toList());
    } catch (_) {}
  }

  Future<void> markWeeklyGrandClaimed() async {
    final key = AppSettingsState.currentUtcWeekKey();
    if (state.claimedWeeklyKeys.contains(key)) return;
    final next = {...state.claimedWeeklyKeys, key};
    state = state.copyWith(claimedWeeklyKeys: next);
    try {
      final prefs = await SharedPreferences.getInstance();
      await prefs.setStringList(_kWeeklyKeys, next.toList());
    } catch (_) {}
  }

  Future<void> markMilestoneClaimed(String id) async {
    if (state.claimedMilestones.contains(id)) return;
    final next = {...state.claimedMilestones, id};
    state = state.copyWith(claimedMilestones: next);
    try {
      final prefs = await SharedPreferences.getInstance();
      await prefs.setStringList(_kMilestones, next.toList());
    } catch (_) {}
  }

  Future<void> recordSolveTelemetry({
    required bool firstTryNoHint,
    int? madnessStreak,
  }) async {
    final nextPerfect = firstTryNoHint ? state.perfectSolveStreak + 1 : 0;
    final nextMadness =
        (madnessStreak != null && madnessStreak > state.bestMadnessStreak)
        ? madnessStreak
        : state.bestMadnessStreak;
    state = state.copyWith(
      perfectSolveStreak: nextPerfect,
      bestMadnessStreak: nextMadness,
    );
    try {
      final prefs = await SharedPreferences.getInstance();
      await prefs.setInt(_kPerfectStreak, nextPerfect);
      await prefs.setInt(_kBestMadness, nextMadness);
    } catch (_) {}
  }

  Future<int> consumeDailyRewardedSlot() async {
    final today = AppSettingsState.todayUtcDate();
    final currentCount = state.rewardedDateUtc == today
        ? state.rewardedClaimedCount
        : 0;
    if (currentCount >= 5) return 0;
    final nextCount = currentCount + 1;
    state = state.copyWith(
      rewardedDateUtc: today,
      rewardedClaimedCount: nextCount,
    );
    try {
      final prefs = await SharedPreferences.getInstance();
      await prefs.setString(_kRewardedDate, today);
      await prefs.setInt(_kRewardedCount, nextCount);
    } catch (_) {}
    return nextCount;
  }

  Future<void> grantStarterPack() async {
    final untilMs = DateTime.now()
        .add(const Duration(hours: 72))
        .millisecondsSinceEpoch;
    final nextOwned = {...state.ownedThemes, AppThemeMode.cobalt};
    state = state.copyWith(
      starterOwned: true,
      ownedThemes: nextOwned,
      adFreeUntilEpochMs: untilMs,
    );
    try {
      final prefs = await SharedPreferences.getInstance();
      await prefs.setBool(_kStarter, true);
      await prefs.setInt(_kAdFreeUntil, untilMs);
      await prefs.setStringList(
        _kOwnedThemes,
        nextOwned.map((m) => m.name).toList(),
      );
    } catch (_) {}
  }

  Future<void> markPortraitEditionIssued(int totalSolves) async {
    state = state.copyWith(
      portraitOwned: true,
      portraitIssuedSolves: totalSolves,
    );
    try {
      final prefs = await SharedPreferences.getInstance();
      await prefs.setBool(_kPortrait, true);
      await prefs.setInt(_kPortraitIssuedSolves, totalSolves);
    } catch (_) {}
  }

  Future<void> grantPatronageEntitlement({
    bool? collector,
    bool? silence,
    bool? portrait,
  }) async {
    state = state.copyWith(
      collectorOwned: collector ?? state.collectorOwned,
      silenceOwned: silence ?? state.silenceOwned,
      portraitOwned: portrait ?? state.portraitOwned,
    );
    try {
      final prefs = await SharedPreferences.getInstance();
      if (collector != null) await prefs.setBool(_kCollector, collector);
      if (silence != null) await prefs.setBool(_kSilence, silence);
      if (portrait != null) await prefs.setBool(_kPortrait, portrait);
    } catch (_) {}
  }

  Future<void> setLocale(String code) async {
    state = state.copyWith(localeCode: code);
    try {
      final prefs = await SharedPreferences.getInstance();
      await prefs.setString(_kLocale, code);
    } catch (_) {}
  }

  Future<void> toggleBgm(bool enabled) async {
    state = state.copyWith(bgmEnabled: enabled);
    try {
      final prefs = await SharedPreferences.getInstance();
      await prefs.setBool(_kBgm, enabled);
    } catch (_) {}
  }

  Future<void> toggleSfx(bool enabled) async {
    state = state.copyWith(sfxEnabled: enabled);
    try {
      final prefs = await SharedPreferences.getInstance();
      await prefs.setBool(_kSfx, enabled);
    } catch (_) {}
  }

  Future<void> toggleHaptics(bool enabled) async {
    state = state.copyWith(hapticsEnabled: enabled);
    try {
      final prefs = await SharedPreferences.getInstance();
      await prefs.setBool(_kHaptics, enabled);
    } catch (_) {}
  }

  Future<void> completeFtue() async {
    state = state.copyWith(ftueCompleted: true);
    try {
      final prefs = await SharedPreferences.getInstance();
      await prefs.setBool(_kFtue, true);
    } catch (_) {}
  }
}

final appSettingsProvider =
    NotifierProvider<AppSettingsNotifier, AppSettingsState>(
      AppSettingsNotifier.new,
    );
