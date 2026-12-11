import 'dart:async';
import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../core/audio/audio_controller.dart';
import '../../core/settings/app_settings.dart';
import '../../core/theme/app_theme.dart';
import '../../core/widgets/florentine_widgets.dart';
import '../../engine/sense_engine.dart';
import '../app_state/app_providers.dart';
import '../app_state/session_coordinator.dart';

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
  final TextEditingController _controller = TextEditingController();
  late String _generatedCode;
  String? _statusMsg;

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
                      onTap: () => context.pop(),
                      child: Text(
                        isId ? '<- Kembali' : '<- Back',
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
                  isId ? 'Kode Tantangan' : 'Challenge Code',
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
                const SizedBox(height: 24),
                ManuscriptCard(
                  palette: p,
                  padding: const EdgeInsets.all(18),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        isId ? 'KODE ANDA' : 'YOUR GENERATED CODE',
                        style: Theme.of(context).textTheme.labelSmall,
                      ),
                      const SizedBox(height: 8),
                      Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          Text(
                            _generatedCode,
                            style: Theme.of(context).textTheme.headlineSmall
                                ?.copyWith(
                                  letterSpacing: 1.8,
                                  color: p.accentSecondary,
                                ),
                          ),
                          Row(
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              IconButton(
                                tooltip: isId ? 'Acak ulang' : 'New code',
                                onPressed: () => setState(() {
                                  _generatedCode = _makeRandomCode();
                                  _statusMsg = null;
                                }),
                                icon: Icon(
                                  Icons.refresh_rounded,
                                  size: 20,
                                  color: p.inkSecondary,
                                ),
                              ),
                              IconButton(
                                tooltip: isId ? 'Salin kode' : 'Copy code',
                                onPressed: () async {
                                  await Clipboard.setData(
                                    ClipboardData(text: _generatedCode),
                                  );
                                  if (!mounted) return;
                                  setState(() {
                                    _statusMsg = isId
                                        ? 'Kode $_generatedCode disalin.'
                                        : 'Copied $_generatedCode.';
                                  });
                                },
                                icon: Icon(
                                  Icons.copy_outlined,
                                  size: 19,
                                  color: p.inkPrimary,
                                ),
                              ),
                            ],
                          ),
                        ],
                      ),
                      const SizedBox(height: 10),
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
                    ],
                  ),
                ),
                const SizedBox(height: 22),
                Text(
                  isId ? 'MASUKKAN KODE TEMAN' : 'ENTER A FRIEND\'S CODE',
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
      ),
    );
  }
}
