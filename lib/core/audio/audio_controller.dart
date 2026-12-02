import 'dart:async';

import 'package:audioplayers/audioplayers.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../settings/app_settings.dart';

enum BgmMood {
  atelier,
  chamber,
  goldenRatio,
  nocturne,
  canon,
  zen,
  enigma,
  madness,
}

class AudioController {
  static const Map<BgmMood, String> _bgmAssets = {
    BgmMood.atelier: 'audio/bgm/phrase_01_atelier_lute.ogg',
    BgmMood.chamber: 'audio/bgm/phrase_02_chamber_strings.ogg',
    BgmMood.goldenRatio: 'audio/bgm/phrase_03_golden_ratio_harp.ogg',
    BgmMood.nocturne: 'audio/bgm/phrase_04_nocturne_cello.ogg',
    BgmMood.canon: 'audio/bgm/phrase_05_harpsichord_canon.ogg',
    BgmMood.zen: 'audio/bgm/phrase_06_quiet_contemplation.ogg',
    BgmMood.enigma: 'audio/bgm/phrase_07_enigma_tension.ogg',
    BgmMood.madness: 'audio/bgm/phrase_08_madness_cadence.ogg',
  };

  final Ref _ref;
  AudioPlayer? _bgmPlayer;
  AudioPlayer? _sfxPlayer;
  BgmMood? _currentMood;
  Timer? _duckTimer;
  static const double _nominalBgmVolume = 0.45;

  AudioController(this._ref);

  Future<void> playBgm(BgmMood mood) async {
    final settings = _ref.read(appSettingsProvider);
    if (!settings.bgmEnabled) {
      await stopBgm();
      return;
    }
    if (_currentMood == mood) return;
    _currentMood = mood;
    try {
      _bgmPlayer ??= AudioPlayer();
      await _bgmPlayer!.setReleaseMode(ReleaseMode.loop);
      await _bgmPlayer!.setVolume(_nominalBgmVolume);
      await _bgmPlayer!.play(AssetSource(_bgmAssets[mood]!));
    } catch (_) {
      // Safe no-op in headless widget tests
    }
  }

  Future<void> stopBgm() async {
    _currentMood = null;
    try {
      await _bgmPlayer?.stop();
    } catch (_) {}
  }

  Future<void> syncBgmPreference(bool enabled) async {
    if (!enabled) {
      await stopBgm();
    } else {
      await playBgm(_currentMood ?? BgmMood.atelier);
    }
  }

  Future<void> playSfx(String fileName, {bool duckBgm = false}) async {
    final settings = _ref.read(appSettingsProvider);
    if (settings.hapticsEnabled) {
      HapticFeedback.selectionClick();
    }
    if (!settings.sfxEnabled) return;
    try {
      if (duckBgm && _bgmPlayer != null) {
        _duckTimer?.cancel();
        await _bgmPlayer!.setVolume(0.16);
        _duckTimer = Timer(const Duration(milliseconds: 900), () async {
          try {
            await _bgmPlayer?.setVolume(_nominalBgmVolume);
          } catch (_) {}
        });
      }
      _sfxPlayer ??= AudioPlayer();
      await _sfxPlayer!.stop();
      await _sfxPlayer!.play(AssetSource('audio/$fileName'));
    } catch (_) {}
  }

  void dispose() {
    _duckTimer?.cancel();
    try {
      _bgmPlayer?.dispose();
      _sfxPlayer?.dispose();
    } catch (_) {}
  }
}

final audioControllerProvider = Provider<AudioController>((ref) {
  final controller = AudioController(ref);
  ref.onDispose(controller.dispose);
  return controller;
});
