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

enum DvsHapticPattern {
  detent,
  tick,
  sealClick,
  correct,
  wrong,
  waxStamp,
  grandResonance,
}

class AudioController {
  static const _hapticChannel = MethodChannel('com.davincisense/keepsake');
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
    AmbientSoundscape.tuscanWind: 'audio/ambient/ambient_tuscan_wind.wav',
    AmbientSoundscape.arnoStream: 'audio/ambient/ambient_arno_stream.wav',
    AmbientSoundscape.quillLibrary: 'audio/ambient/ambient_quill_library.wav',
    AmbientSoundscape.clocktowerTick:
        'audio/ambient/ambient_clocktower_tick.wav',
    AmbientSoundscape.venetianHarbor:
        'audio/ambient/ambient_venetian_harbor.wav',
    AmbientSoundscape.distantThunder:
        'audio/ambient/ambient_distant_thunder.wav',
    AmbientSoundscape.monasteryBells:
        'audio/ambient/ambient_monastery_bells.wav',
  };

  final Ref _ref;
  AudioPlayer? _bgmPlayer;
  AudioPlayer? _ambientPlayerA;
  AudioPlayer? _ambientPlayerB;
  bool _useAmbientA = true;
  int _ambientToken = 0;
  Timer? _ambientOverlapTimer;
  Timer? _ambientPreviewTimer;
  AudioPlayer? _sfxPlayer;
  bool _contextConfigured = false;
  bool _sfxConfigured = false;
  BgmMood? _currentMood;
  AmbientSoundscape _currentAmbient = AmbientSoundscape.none;
  bool _isStartingBgm = false;
  bool _isInBackground = false;
  Timer? _duckTimer;
  double get _effectiveBgmVolume =>
      _ref.read(appSettingsProvider).bgmVolume.clamp(0.0, 1.0);

  double get _effectiveAmbientVolume =>
      _ref.read(appSettingsProvider).ambientVolume.clamp(0.0, 1.0);

  double get _effectiveSfxVolume =>
      _ref.read(appSettingsProvider).sfxVolume.clamp(0.0, 1.0);

  Future<void> setBgmVolumeLive(double volume) async {
    final v = volume.clamp(0.0, 1.0);
    try {
      if (v <= 0.01) {
        await stopBgm();
      } else {
        if (_bgmPlayer?.state == PlayerState.playing) {
          await _bgmPlayer?.setVolume(v);
        } else if (!_isInBackground) {
          await playBgm(_currentMood ?? BgmMood.atelier, forceRestart: true);
        }
      }
    } catch (_) {}
  }

  Future<void> setAmbientVolumeLive(double volume) async {
    final v = volume.clamp(0.0, 1.0);
    try {
      await _ambientPlayerA?.setVolume(v);
      await _ambientPlayerB?.setVolume(v);
    } catch (_) {}
  }

  Future<void> vibrate(DvsHapticPattern pattern, {int? overrideLevel}) async {
    final settings = _ref.read(appSettingsProvider);
    final level = overrideLevel ?? settings.hapticsLevel;
    if (overrideLevel == null && (!settings.hapticsEnabled || level <= 0)) {
      return;
    }
    if (level <= 0) return;
    try {
      await _hapticChannel.invokeMethod<bool>('vibrate', {
        'pattern': pattern.name,
        'level': level.clamp(1, 3),
      });
    } catch (_) {
      // Fallback for iOS / headless tests
      switch (pattern) {
        case DvsHapticPattern.detent:
        case DvsHapticPattern.tick:
          HapticFeedback.selectionClick();
          break;
        case DvsHapticPattern.sealClick:
        case DvsHapticPattern.correct:
          HapticFeedback.mediumImpact();
          break;
        case DvsHapticPattern.wrong:
        case DvsHapticPattern.waxStamp:
        case DvsHapticPattern.grandResonance:
          HapticFeedback.heavyImpact();
          break;
      }
    }
  }

  void triggerHaptic([int? overrideLevel]) {
    unawaited(
      vibrate(DvsHapticPattern.sealClick, overrideLevel: overrideLevel),
    );
  }

  // 18.0s track with 1.2s cosine fade-in/out -> overlap every 16.8s for 0ms gap.
  static const Duration _ambientOverlapInterval = Duration(milliseconds: 16800);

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
      await player.setVolume(_effectiveBgmVolume);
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

  /// Plays a 10-second try-before-you-buy ambient sample, then restores
  /// the player's previously active ambient soundscape (or stops if Off).
  Future<void> previewAmbientSample(AmbientSoundscape scape) async {
    if (scape == AmbientSoundscape.none) return;
    _ambientPreviewTimer?.cancel();
    await playAmbient(scape, fromPreview: true);
    _ambientPreviewTimer = Timer(const Duration(seconds: 10), () {
      _ambientPreviewTimer = null;
      final active = _ref.read(appSettingsProvider).activeSoundscape;
      unawaited(playAmbient(active));
    });
  }

  /// Plays a dedicated layered ambient soundscape independently of BGM toggle
  /// using dual-player overlap crossfading so Android MediaPlayer never gaps.
  Future<void> playAmbient(
    AmbientSoundscape scape, {
    bool fromPreview = false,
  }) async {
    if (!fromPreview) {
      _ambientPreviewTimer?.cancel();
      _ambientPreviewTimer = null;
    }
    _currentAmbient = scape;
    final token = ++_ambientToken;
    _ambientOverlapTimer?.cancel();
    _ambientOverlapTimer = null;
    if (scape == AmbientSoundscape.none) {
      await stopAmbient();
      return;
    }
    if (_isInBackground) return;
    final asset = _ambientAssets[scape];
    if (asset == null) return;
    try {
      await _configureAudioContextOnce();
      await _ambientPlayerA?.stop();
      await _ambientPlayerB?.stop();
      _useAmbientA = true;
      await _triggerAmbientSlot(asset, token);
      if (token != _ambientToken || _isInBackground) return;
      _ambientOverlapTimer = Timer.periodic(_ambientOverlapInterval, (_) {
        if (token != _ambientToken || _isInBackground) {
          _ambientOverlapTimer?.cancel();
          return;
        }
        unawaited(_triggerAmbientSlot(asset, token));
      });
    } catch (e) {
      debugPrint('[AudioController] playAmbient error: $e');
    }
  }

  Future<void> _triggerAmbientSlot(String asset, int token) async {
    if (token != _ambientToken || _isInBackground) return;
    final useA = _useAmbientA;
    _useAmbientA = !_useAmbientA;
    final player = useA
        ? (_ambientPlayerA ??= AudioPlayer())
        : (_ambientPlayerB ??= AudioPlayer());
    try {
      await player.stop();
      await player.setPlayerMode(PlayerMode.mediaPlayer);
      await player.setReleaseMode(ReleaseMode.stop);
      await player.setVolume(_effectiveAmbientVolume);
      await player.play(AssetSource(asset));
      if (_isInBackground || token != _ambientToken) {
        await player.pause();
      }
    } catch (e) {
      debugPrint('[AudioController] ambient slot error: $e');
    }
  }

  Future<void> stopAmbient() async {
    _ambientToken++;
    _ambientOverlapTimer?.cancel();
    _ambientOverlapTimer = null;
    try {
      await _ambientPlayerA?.stop();
      await _ambientPlayerB?.stop();
    } catch (e) {
      debugPrint('[AudioController] stopAmbient error: $e');
    }
  }

  /// Pauses BGM and layered ambient unconditionally when the app moves to background.
  Future<void> pauseBgm() async {
    _isInBackground = true;
    _ambientOverlapTimer?.cancel();
    _ambientOverlapTimer = null;
    _ambientPreviewTimer?.cancel();
    _ambientPreviewTimer = null;
    try {
      final player = _bgmPlayer;
      if (player != null) {
        await player.pause();
        debugPrint('[AudioController] BGM paused (background).');
      }
      await _ambientPlayerA?.pause();
      await _ambientPlayerB?.pause();
    } catch (e) {
      debugPrint('[AudioController] pauseBgm error: $e');
    }
  }

  /// Resumes BGM (if enabled) and layered ambient (independent of BGM toggle) on foreground.
  Future<void> resumeBgm() async {
    _isInBackground = false;
    final settings = _ref.read(appSettingsProvider);
    try {
      if (settings.bgmEnabled) {
        final player = _bgmPlayer;
        if (player != null &&
            _currentMood != null &&
            player.state == PlayerState.paused) {
          await player.setVolume(_effectiveBgmVolume);
          await player.resume();
          debugPrint('[AudioController] BGM resumed.');
        } else if (_currentMood != null) {
          await playBgm(_currentMood!, forceRestart: true);
        }
      }
      if (_currentAmbient != AmbientSoundscape.none) {
        await playAmbient(_currentAmbient);
      }
    } catch (e) {
      debugPrint('[AudioController] resumeBgm error: $e');
    }
  }

  /// Toggles only musical BGM; ambient soundscapes stay active independently.
  Future<void> syncBgmPreference(bool enabled) async {
    if (!enabled) {
      await stopBgm();
    } else {
      await playBgm(_currentMood ?? BgmMood.atelier, forceRestart: true);
    }
  }

  Future<void> playSfx(String fileName, {bool duckBgm = false}) async {
    final settings = _ref.read(appSettingsProvider);
    if (!settings.sfxEnabled || settings.sfxVolume <= 0.01) return;
    try {
      await _configureAudioContextOnce();
      if (duckBgm && _bgmPlayer != null) {
        _duckTimer?.cancel();
        unawaited(_bgmPlayer!.setVolume(_effectiveBgmVolume * 0.36));
        _duckTimer = Timer(const Duration(milliseconds: 900), () async {
          try {
            await _bgmPlayer?.setVolume(_effectiveBgmVolume);
          } catch (_) {}
        });
      }
      final sfx = _sfxPlayer ??= AudioPlayer();
      if (!_sfxConfigured) {
        _sfxConfigured = true;
        await sfx.setPlayerMode(PlayerMode.lowLatency);
        await sfx.setReleaseMode(ReleaseMode.stop);
      }
      await sfx.play(
        AssetSource('audio/$fileName'),
        volume: _effectiveSfxVolume,
      );
    } catch (e) {
      debugPrint('[AudioController] playSfx error: $e');
    }
  }

  void dispose() {
    _duckTimer?.cancel();
    _ambientOverlapTimer?.cancel();
    _ambientPreviewTimer?.cancel();
    try {
      _bgmPlayer?.dispose();
      _ambientPlayerA?.dispose();
      _ambientPlayerB?.dispose();
      _sfxPlayer?.dispose();
    } catch (_) {}
  }
}

final audioControllerProvider = Provider<AudioController>((ref) {
  final controller = AudioController(ref);
  ref.onDispose(controller.dispose);
  return controller;
});
