import 'dart:async';

import 'package:audioplayers/audioplayers.dart';
import 'package:flutter/foundation.dart';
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

  static const Map<AmbientSoundscape, String> _ambientAssets = {
    AmbientSoundscape.firenzeRain: 'audio/ambient/ambient_firenze_rain.wav',
    AmbientSoundscape.atelierHearth: 'audio/ambient/ambient_atelier_hearth.wav',
    AmbientSoundscape.nocturneHall: 'audio/ambient/ambient_nocturne_hall.wav',
  };

  final Ref _ref;
  AudioPlayer? _bgmPlayer;
  AudioPlayer? _ambientPlayer;
  AudioPlayer? _sfxPlayer;
  bool _contextConfigured = false;
  bool _sfxConfigured = false;
  BgmMood? _currentMood;
  AmbientSoundscape _currentAmbient = AmbientSoundscape.none;
  bool _isStartingBgm = false;
  bool _isInBackground = false;
  Timer? _duckTimer;
  static const double _nominalBgmVolume = 0.55;
  static const double _nominalAmbientVolume = 0.38;

  AudioController(this._ref);

  Future<void> _configureAudioContextOnce() async {
    if (_contextConfigured) return;
    _contextConfigured = true;
    try {
      await AudioPlayer.global.setAudioContext(
        AudioContext(
          android: const AudioContextAndroid(
            isSpeakerphoneOn: false,
            stayAwake: false,
            contentType: AndroidContentType.music,
            usageType: AndroidUsageType.game,
            audioFocus: AndroidAudioFocus.none,
          ),
          iOS: AudioContextIOS(
            category: AVAudioSessionCategory.playback,
            options: const {AVAudioSessionOptions.mixWithOthers},
          ),
        ),
      );
      debugPrint('[AudioController] AudioContext configured cleanly.');
    } catch (e) {
      debugPrint('[AudioController] setAudioContext error: $e');
    }
  }

  Future<void> playBgm(BgmMood mood, {bool forceRestart = false}) async {
    final settings = _ref.read(appSettingsProvider);
    if (!settings.bgmEnabled) {
      await stopBgm();
      return;
    }
    if (_isInBackground) {
      _currentMood = mood;
      return;
    }
    if (_isStartingBgm) return;
    if (!forceRestart &&
        _currentMood == mood &&
        _bgmPlayer?.state == PlayerState.playing) {
      return;
    }
    _isStartingBgm = true;
    _currentMood = mood;
    try {
      await _configureAudioContextOnce();
      final player = _bgmPlayer ??= AudioPlayer();
      await player.setPlayerMode(PlayerMode.mediaPlayer);
      await player.setReleaseMode(ReleaseMode.loop);
      await player.setVolume(_nominalBgmVolume);
      await player.play(AssetSource(_bgmAssets[mood]!));
      if (_isInBackground) {
        await player.pause();
      } else {
        debugPrint('[AudioController] Playing BGM: ${_bgmAssets[mood]}');
      }
    } catch (e) {
      debugPrint('[AudioController] playBgm error: $e');
    } finally {
      _isStartingBgm = false;
    }
  }

  Future<void> stopBgm() async {
    _currentMood = null;
    try {
      await _bgmPlayer?.stop();
    } catch (e) {
      debugPrint('[AudioController] stopBgm error: $e');
    }
  }

  /// Plays a dedicated layered ambient soundscape alongside the lute BGM.
  Future<void> playAmbient(AmbientSoundscape scape) async {
    _currentAmbient = scape;
    final settings = _ref.read(appSettingsProvider);
    if (!settings.bgmEnabled || scape == AmbientSoundscape.none) {
      await stopAmbient();
      return;
    }
    if (_isInBackground) return;
    final asset = _ambientAssets[scape];
    if (asset == null) return;
    try {
      await _configureAudioContextOnce();
      final player = _ambientPlayer ??= AudioPlayer();
      await player.setPlayerMode(PlayerMode.mediaPlayer);
      await player.setReleaseMode(ReleaseMode.loop);
      await player.setVolume(_nominalAmbientVolume);
      await player.play(AssetSource(asset));
      if (_isInBackground) {
        await player.pause();
      }
    } catch (e) {
      debugPrint('[AudioController] playAmbient error: $e');
    }
  }

  Future<void> stopAmbient() async {
    try {
      await _ambientPlayer?.stop();
    } catch (e) {
      debugPrint('[AudioController] stopAmbient error: $e');
    }
  }

  /// Pauses BGM and layered ambient unconditionally when the app moves to background.
  Future<void> pauseBgm() async {
    _isInBackground = true;
    try {
      final player = _bgmPlayer;
      if (player != null) {
        await player.pause();
        debugPrint('[AudioController] BGM paused (background).');
      }
      await _ambientPlayer?.pause();
    } catch (e) {
      debugPrint('[AudioController] pauseBgm error: $e');
    }
  }

  /// Resumes BGM and layered ambient when returning to foreground.
  Future<void> resumeBgm() async {
    _isInBackground = false;
    final settings = _ref.read(appSettingsProvider);
    if (!settings.bgmEnabled) return;
    try {
      final player = _bgmPlayer;
      if (player != null &&
          _currentMood != null &&
          player.state == PlayerState.paused) {
        await player.setVolume(_nominalBgmVolume);
        await player.resume();
        debugPrint('[AudioController] BGM resumed.');
      } else if (_currentMood != null) {
        await playBgm(_currentMood!, forceRestart: true);
      }
      if (_currentAmbient != AmbientSoundscape.none) {
        final amb = _ambientPlayer;
        if (amb != null && amb.state == PlayerState.paused) {
          await amb.setVolume(_nominalAmbientVolume);
          await amb.resume();
        } else {
          await playAmbient(_currentAmbient);
        }
      }
    } catch (e) {
      debugPrint('[AudioController] resumeBgm error: $e');
    }
  }

  Future<void> syncBgmPreference(bool enabled) async {
    if (!enabled) {
      await stopBgm();
      await stopAmbient();
    } else {
      await playBgm(_currentMood ?? BgmMood.atelier, forceRestart: true);
      final scape = _ref.read(appSettingsProvider).activeSoundscape;
      if (scape != AmbientSoundscape.none) {
        await playAmbient(scape);
      }
    }
  }

  Future<void> playSfx(String fileName, {bool duckBgm = false}) async {
    final settings = _ref.read(appSettingsProvider);
    if (settings.hapticsEnabled) {
      HapticFeedback.selectionClick();
    }
    if (!settings.sfxEnabled) return;
    try {
      await _configureAudioContextOnce();
      if (duckBgm && _bgmPlayer != null) {
        _duckTimer?.cancel();
        unawaited(_bgmPlayer!.setVolume(0.20));
        _duckTimer = Timer(const Duration(milliseconds: 900), () async {
          try {
            await _bgmPlayer?.setVolume(_nominalBgmVolume);
          } catch (_) {}
        });
      }
      final sfx = _sfxPlayer ??= AudioPlayer();
      if (!_sfxConfigured) {
        _sfxConfigured = true;
        await sfx.setPlayerMode(PlayerMode.lowLatency);
        await sfx.setReleaseMode(ReleaseMode.stop);
      }
      await sfx.play(AssetSource('audio/$fileName'), volume: 0.85);
    } catch (e) {
      debugPrint('[AudioController] playSfx error: $e');
    }
  }

  void dispose() {
    _duckTimer?.cancel();
    try {
      _bgmPlayer?.dispose();
      _ambientPlayer?.dispose();
      _sfxPlayer?.dispose();
    } catch (_) {}
  }
}

final audioControllerProvider = Provider<AudioController>((ref) {
  final controller = AudioController(ref);
  ref.onDispose(controller.dispose);
  return controller;
});
