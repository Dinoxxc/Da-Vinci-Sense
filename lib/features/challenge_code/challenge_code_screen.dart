import 'dart:async';
import 'dart:math' as math;
import 'dart:ui' as ui;

import 'package:flutter/material.dart';
import 'package:flutter/rendering.dart';
import 'package:flutter/services.dart';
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
import '../experiment_player/primitive_painter.dart';

/// Offline Challenge Code Screen (AGENTS.md §4.2):
/// Lets two players solve the exact same deterministic procedural study offline
/// by sharing a compact code (e.g. DVS-4821-T4) — 0 Insight / 0 XP / 0 Ads.
class ChallengeCodeScreen extends ConsumerStatefulWidget {
  const ChallengeCodeScreen({super.key});

  @override
  ConsumerState<ChallengeCodeScreen> createState() =>
      _ChallengeCodeScreenState();
}

class _ChallengeCodeScreenState extends ConsumerState<ChallengeCodeScreen> {
  static const _keepsakeChannel = MethodChannel('com.davincisense/keepsake');
  final TextEditingController _controller = TextEditingController();
  final GlobalKey _cardBoundaryKey = GlobalKey();
  late String _generatedCode;
  String? _statusMsg;
  bool _sharingCard = false;

  PuzzleItem _previewPuzzleForCode(String code) {
    final engine = ref.read(senseEngineProvider);
    final seed = ProceduralPuzzleGenerator.derivePersonalSeed(
      installSalt: 'challenge_code_v1',
      mode: code,
      episodeIndex: 1,
    );
    var tier = DifficultyTier.t4;
    final match = RegExp(r'-T(\d+)$').firstMatch(code);
    if (match != null) {
      final parsed = int.tryParse(match.group(1) ?? '');
      if (parsed != null && parsed >= 1 && parsed <= 10) {
        tier = DifficultyTier.values[parsed - 1];
      }
    }
    return engine.proceduralGenerator.generate(seed: seed, tier: tier).puzzle;
  }

  Future<void> _shareChallengeCard({required bool isId}) async {
    if (_sharingCard) return;
    setState(() => _sharingCard = true);
    try {
      await WidgetsBinding.instance.endOfFrame;
      final boundary =
          _cardBoundaryKey.currentContext?.findRenderObject()
              as RenderRepaintBoundary?;
      if (boundary == null) return;
      final image = await boundary.toImage(pixelRatio: 2.8);
      final byteData = await image.toByteData(format: ui.ImageByteFormat.png);
      image.dispose();
      if (byteData == null) return;
      final bytes = byteData.buffer.asUint8List();
      await _keepsakeChannel.invokeMethod('shareImage', {
        'bytes': bytes,
        'fileName': 'dvs_challenge_${_generatedCode.replaceAll('-', '_')}.png',
        'text': isId
            ? 'Bisakah kamu memecahkan tantangan Da Vinci Sense ini? Kode: $_generatedCode'
            : 'Can you solve this Da Vinci Sense study? Code: $_generatedCode',
      });
      if (mounted) {
        setState(() {
          _statusMsg = isId
              ? 'Kartu tantangan siap dibagikan.'
              : 'Challenge card ready to share.';
        });
      }
    } catch (_) {
      await Clipboard.setData(ClipboardData(text: _generatedCode));
      if (mounted) {
        setState(() {
          _statusMsg = isId
              ? 'Kode $_generatedCode disalin ke clipboard.'
              : 'Copied $_generatedCode to clipboard.';
        });
      }
    } finally {
      if (mounted) setState(() => _sharingCard = false);
    }
  }

  @override
  void initState() {
    super.initState();
    _generatedCode = _makeRandomCode();
  }

  String _makeRandomCode() {
    final rng = math.Random();
    final numPart = 1000 + rng.nextInt(9000);
    final tierPart = 1 + rng.nextInt(7);
    return 'DVS-$numPart-T$tierPart';
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  void _launchCode(String rawCode) {
    final code = rawCode.trim().toUpperCase();
    if (code.isEmpty) {
      setState(() {
        _statusMsg = ref.read(appSettingsProvider).localeCode == 'id'
            ? 'Masukkan kode tantangan terlebih dahulu.'
            : 'Enter a challenge code first.';
      });
      return;
    }

    final engine = ref.read(senseEngineProvider);
    final seed = ProceduralPuzzleGenerator.derivePersonalSeed(
      installSalt: 'challenge_code_v1',
      mode: code,
      episodeIndex: 1,
    );

    // Optional tier suffix -T1..-T10
    var tier = DifficultyTier.t4;
    final match = RegExp(r'-T(\d+)$').firstMatch(code);
    if (match != null) {
      final parsed = int.tryParse(match.group(1) ?? '');
      if (parsed != null && parsed >= 1 && parsed <= 10) {
        tier = DifficultyTier.values[parsed - 1];
      }
    }

    final generated = engine.proceduralGenerator.generate(
      seed: seed,
      tier: tier,
    );
    unawaited(ref.read(audioControllerProvider).playSfx('sfx_page_turn.wav'));

    context.push(
      '/play',
      extra: {
        'sessionKind': PlaySessionKind.infinitum,
        'payload': ActiveExperimentPayload(
          puzzle: generated.puzzle,
          mode: 'challenge_code',
          entryPath: 'challenge_code',
          canonicalSignature: null, // No procedural reward for Challenge Code
          templateId: generated.templateId,
        ),
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    final settings = ref.watch(appSettingsProvider);
    final p = DvsPalette.of(settings.themeMode);
    final isId = settings.localeCode == 'id';

    return Scaffold(
      body: ParchmentBackdrop(
        mode: settings.themeMode,
        child: SafeArea(
          child: Padding(
            padding: const EdgeInsets.fromLTRB(26, 18, 26, 24),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    TouchLink(
                      onTap: () => context.safePop(),
                      child: Text(
                        '<- ${AppLocalizations.of(context)!.actionBack}',
                        style: TextStyle(
                          fontFamily: 'CormorantGaramond',
                          fontStyle: FontStyle.italic,
                          fontSize: 16,
                          color: p.inkSecondary,
                        ),
                      ),
                    ),
                    Text(
                      'OFFLINE SEED',
                      style: Theme.of(context).textTheme.labelSmall,
                    ),
                  ],
                ),
                const SizedBox(height: 10),
                Text(
                  AppLocalizations.of(context)!.challengeTitle,
                  style: Theme.of(context).textTheme.headlineMedium,
                ),
                const SizedBox(height: 4),
                Text(
                  isId
                      ? 'Bagikan kode pendek untuk memainkan soal yang persis sama secara offline bersama teman.'
                      : 'Share a compact code to solve the exact same deterministic study offline with a friend.',
                  style: TextStyle(
                    fontFamily: 'CormorantGaramond',
                    fontStyle: FontStyle.italic,
                    fontSize: 15,
                    color: p.inkSecondary,
                  ),
                ),
                const SizedBox(height: 16),
                Expanded(
                  child: SingleChildScrollView(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        RepaintBoundary(
                          key: _cardBoundaryKey,
                          child: ColoredBox(
                            color: p.bgCanvas,
                            child: Padding(
                              padding: const EdgeInsets.all(8),
                              child: ManuscriptCard(
                                palette: p,
                                showFlourish: true,
                                padding: const EdgeInsets.all(16),
                                child: Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    Row(
                                      mainAxisAlignment:
                                          MainAxisAlignment.spaceBetween,
                                      children: [
                                        Text(
                                          'DA VINCI SENSE · CHALLENGE',
                                          style: Theme.of(context)
                                              .textTheme
                                              .labelSmall,
                                        ),
                                        Text(
                                          _generatedCode,
                                          style: Theme.of(context)
                                              .textTheme
                                              .labelSmall
                                              ?.copyWith(
                                                letterSpacing: 1.4,
                                                color: p.accentSecondary,
                                              ),
                                        ),
                                      ],
                                    ),
                                    const SizedBox(height: 10),
                                    SizedBox(
                                      height: 120,
                                      width: double.infinity,
                                      child: CustomPaint(
                                        size: Size.infinite,
                                        painter: PrimitiveCanvasPainter(
                                          puzzle: _previewPuzzleForCode(
                                            _generatedCode,
                                          ),
                                          palette: p,
                                        ),
                                      ),
                                    ),
                                    const SizedBox(height: 8),
                                    Center(
                                      child: Text(
                                        isId
                                            ? 'Bisakah kamu memecahkan hukum visual ini?'
                                            : 'Can you deduce this visual law?',
                                        style: TextStyle(
                                          fontFamily: 'CormorantGaramond',
                                          fontStyle: FontStyle.italic,
                                          fontSize: 13.5,
                                          color: p.inkSecondary,
                                        ),
                                      ),
                                    ),
                                  ],
                                ),
                              ),
                            ),
                          ),
                        ),
                        const SizedBox(height: 10),
                        Row(
                          children: [
                            Expanded(
                              child: OutlinedButton.icon(
                                onPressed: () => setState(() {
                                  _generatedCode = _makeRandomCode();
                                  _statusMsg = null;
                                }),
                                icon: const Icon(
                                  Icons.refresh_rounded,
                                  size: 17,
                                ),
                                label: Text(isId ? 'Acak' : 'Shuffle'),
                              ),
                            ),
                            const SizedBox(width: 8),
                            Expanded(
                              child: OutlinedButton.icon(
                                onPressed: _sharingCard
                                    ? null
                                    : () => _shareChallengeCard(isId: isId),
                                icon: const Icon(
                                  Icons.share_outlined,
                                  size: 17,
                                ),
                                label: Text(
                                  isId ? 'Bagikan Kartu' : 'Share Card',
                                ),
                              ),
                            ),
                          ],
                        ),
                        const SizedBox(height: 8),
                        SizedBox(
                          width: double.infinity,
                          child: FlorentineButton(
                            palette: p,
                            label: isId
                                ? 'Mainkan Kode Ini ->'
                                : 'Play This Code ->',
                            onPressed: () => _launchCode(_generatedCode),
                          ),
                        ),
                        const SizedBox(height: 18),
                        Text(
                          isId
                              ? 'MASUKKAN KODE TEMAN'
                              : 'ENTER A FRIEND\'S CODE',
                          style: Theme.of(context).textTheme.labelSmall,
                        ),
                        const SizedBox(height: 8),
                        TextField(
                          controller: _controller,
                          textCapitalization: TextCapitalization.characters,
                          style: TextStyle(
                            fontFamily: 'CormorantGaramond',
                            fontSize: 19,
                            letterSpacing: 1.4,
                            color: p.inkPrimary,
                          ),
                          decoration: InputDecoration(
                            hintText: 'DVS-4821-T4',
                            hintStyle: TextStyle(
                              fontFamily: 'CormorantGaramond',
                              fontStyle: FontStyle.italic,
                              color: p.inkSecondary.withValues(alpha: 0.6),
                            ),
                            filled: true,
                            fillColor: p.bgSurface.withValues(alpha: 0.7),
                            border: OutlineInputBorder(
                              borderRadius: BorderRadius.circular(10),
                              borderSide: BorderSide(color: p.borderHairline),
                            ),
                          ),
                          onSubmitted: _launchCode,
                        ),
                        const SizedBox(height: 12),
                        SizedBox(
                          width: double.infinity,
                          child: OutlinedButton(
                            onPressed: () => _launchCode(_controller.text),
                            child: Text(
                              isId ? 'Buka Tantangan ->' : 'Open Challenge ->',
                            ),
                          ),
                        ),
                        if (_statusMsg != null) ...[
                          const SizedBox(height: 12),
                          Text(
                            _statusMsg!,
                            style: TextStyle(
                              fontFamily: 'CormorantGaramond',
                              fontStyle: FontStyle.italic,
                              fontSize: 14.5,
                              color: p.accentSecondary,
                            ),
                          ),
                        ],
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
