import 'package:da_vinci_sense/core/theme/app_theme.dart';
import 'package:da_vinci_sense/data/db/app_database.dart';
import 'package:da_vinci_sense/engine/sense_engine.dart';
import 'package:da_vinci_sense/features/app_state/app_providers.dart';
import 'package:da_vinci_sense/features/app_state/session_coordinator.dart';
import 'package:da_vinci_sense/features/experiment_player/experiment_player_screen.dart';
import 'package:da_vinci_sense/features/experiment_player/primitive_painter.dart';
import 'package:da_vinci_sense/l10n/app_localizations.dart';
import 'package:da_vinci_sense/main.dart';
import 'package:drift/native.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';

void main() {
  testWidgets('DaVinciSenseApp renders FTUE and navigates to 4-Hub shell', (
    tester,
  ) async {
    SharedPreferences.setMockInitialValues({'dvs_ftue': false});
    final db = AppDatabase(NativeDatabase.memory());

    await tester.pumpWidget(
      ProviderScope(
        overrides: [databaseProvider.overrideWithValue(db)],
        child: const DaVinciSenseApp(),
      ),
    );
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 100));

    expect(find.text('Da Vinci Sense'), findsOneWidget);
    expect(find.text('Enter the Atelier'), findsOneWidget);

    await tester.tap(find.text('Enter the Atelier'));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 200));

    expect(find.text('Quick Play'), findsWidgets);
    expect(find.text('Chronicle'), findsOneWidget);
    expect(find.text('Infinitum'), findsOneWidget);
    expect(find.text('My Mind'), findsOneWidget);

    // Unmount widget tree and flush Drift StreamQueryStore zero-duration timers
    await tester.pumpWidget(const SizedBox.shrink());
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 50));
    await db.close();
  });

  testWidgets('PrimitiveCanvasPainter paints all 9 visual primitives cleanly', (
    tester,
  ) async {
    const gen = ProceduralPuzzleGenerator();
    for (final templateId in ProceduralPuzzleGenerator.allTemplateIds) {
      final generated = gen.generate(
        seed: 4242,
        tier: DifficultyTier.t3,
        forcedTemplateId: templateId,
      );
      await tester.pumpWidget(
        MaterialApp(
          home: Scaffold(
            body: Center(
              child: SizedBox(
                width: 320,
                height: 170,
                child: CustomPaint(
                  painter: PrimitiveCanvasPainter(
                    puzzle: generated.puzzle,
                    palette: DvsPalette.renaissance,
                  ),
                ),
              ),
            ),
          ),
        ),
      );
      expect(find.byType(CustomPaint), findsWidgets);
    }
  });

  testWidgets(
    'ExperimentPlayerScreen solves and advances to Next Experiment without popping',
    (tester) async {
      SharedPreferences.setMockInitialValues({'dvs_ftue': true});
      final db = AppDatabase(NativeDatabase.memory());
      const gen = ProceduralPuzzleGenerator();
      final initial = gen.generate(
        seed: 777,
        tier: DifficultyTier.t2,
        forcedTemplateId: 'tpl_num_poly_seq',
      );
      final payload = ActiveExperimentPayload(
        puzzle: initial.puzzle,
        entryPath: 'manual',
        mode: 'chronicle',
        codexId: 'codex_01',
        codexSlot: 1,
      );

      await tester.pumpWidget(
        ProviderScope(
          overrides: [databaseProvider.overrideWithValue(db)],
          child: MaterialApp(
            localizationsDelegates: AppLocalizations.localizationsDelegates,
            supportedLocales: AppLocalizations.supportedLocales,
            home: ExperimentPlayerScreen(
              sessionKind: PlaySessionKind.chronicle,
              initialPayload: payload,
            ),
          ),
        ),
      );
      await tester.pump();

      expect(find.text('1 / 50'), findsOneWidget);

      // Tap the expected option card via Semantics label
      final expectedId = initial.puzzle.solution.expectedOptionIds.first;
      final expectedOpt = initial.puzzle.options.firstWhere(
        (o) => o.optionId == expectedId,
      );
      await tester.tap(find.bySemanticsLabel(expectedOpt.label.en));
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 200));

      expect(find.text('Next Experiment'), findsOneWidget);
      await tester.tap(find.text('Next Experiment'));
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 200));

      expect(find.text('2 / 50'), findsOneWidget);

      await tester.pumpWidget(const SizedBox.shrink());
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 50));
      await db.close();
    },
  );
}
