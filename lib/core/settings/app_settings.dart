import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../theme/app_theme.dart';

class AppSettingsState {
  final AppThemeMode themeMode;
  final String localeCode;
  final bool bgmEnabled;
  final bool sfxEnabled;
  final bool hapticsEnabled;
  final bool ftueCompleted;

  const AppSettingsState({
    this.themeMode = AppThemeMode.renaissance,
    this.localeCode = 'en',
    this.bgmEnabled = true,
    this.sfxEnabled = true,
    this.hapticsEnabled = true,
    this.ftueCompleted = false,
  });

  AppSettingsState copyWith({
    AppThemeMode? themeMode,
    String? localeCode,
    bool? bgmEnabled,
    bool? sfxEnabled,
    bool? hapticsEnabled,
    bool? ftueCompleted,
  }) {
    return AppSettingsState(
      themeMode: themeMode ?? this.themeMode,
      localeCode: localeCode ?? this.localeCode,
      bgmEnabled: bgmEnabled ?? this.bgmEnabled,
      sfxEnabled: sfxEnabled ?? this.sfxEnabled,
      hapticsEnabled: hapticsEnabled ?? this.hapticsEnabled,
      ftueCompleted: ftueCompleted ?? this.ftueCompleted,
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

  @override
  AppSettingsState build() {
    _loadFromPrefs();
    return const AppSettingsState();
  }

  Future<void> _loadFromPrefs() async {
    try {
      final prefs = await SharedPreferences.getInstance();
      final themeName = prefs.getString(_kTheme);
      final mode = AppThemeMode.values.firstWhere(
        (m) => m.name == themeName,
        orElse: () => AppThemeMode.renaissance,
      );
      state = AppSettingsState(
        themeMode: mode,
        localeCode: prefs.getString(_kLocale) ?? 'en',
        bgmEnabled: prefs.getBool(_kBgm) ?? true,
        sfxEnabled: prefs.getBool(_kSfx) ?? true,
        hapticsEnabled: prefs.getBool(_kHaptics) ?? true,
        ftueCompleted: prefs.getBool(_kFtue) ?? false,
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
