import 'package:echoclass/core/models/scanned_object.dart';
import 'package:echoclass/core/theme/app_theme.dart';
import 'package:echoclass/features/analyzing/application/analysis_controller.dart';
import 'package:echoclass/features/result/presentation/result_screen.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';

import '../fixtures/vision_response_fixtures.dart';

class _SeededAnalysisController extends AnalysisController {
  _SeededAnalysisController(this._seeded);

  final ScannedObject _seeded;

  @override
  AnalysisState build() {
    return AnalysisState(
      status: AnalysisStatus.succeeded,
      localPhotoPath: _seeded.localPhotoPath,
      result: _seeded,
    );
  }
}

void main() {
  for (final theme in [AppTheme.lightTheme, AppTheme.darkTheme]) {
    final mode = theme.brightness == Brightness.dark ? 'Dark' : 'Light';

    testWidgets(
      'ResultScreen shows all tabs, parity, disclosures, and hides unbuilt buttons at 320px ($mode)',
      (tester) async {
        tester.view.physicalSize = const Size(320, 640);
        tester.view.devicePixelRatio = 1;
        addTearDown(tester.view.reset);

        final sample = VisionResponseFixtures.sampleHighObject();

        await tester.pumpWidget(
          ProviderScope(
            overrides: [
              analysisControllerProvider.overrideWith(
                () => _SeededAnalysisController(sample),
              ),
            ],
            child: MaterialApp(
              theme: theme,
              home: const ResultScreen(),
            ),
          ),
        );
        await tester.pumpAndSettle();

        // Badges, AI label, category (both Light & Dark!), no percentages.
        expect(find.text('High'), findsOneWidget);
        expect(find.text('AI-generated'), findsOneWidget);
        expect(find.text('Electrical'), findsOneWidget);
        expect(find.textContaining('%'), findsNothing);
        expect(find.text('3-Phase Induction Motor'), findsOneWidget);
        expect(
          find.textContaining('Verify all safety steps with an instructor'),
          findsOneWidget,
        );

        // Unbuilt buttons strictly hidden for Phase 3.
        expect(find.text('Ask'), findsNothing);
        expect(find.text('Quiz'), findsNothing);
        expect(find.text('Save'), findsNothing);
        expect(find.text('3D View'), findsNothing);
        expect(find.bySemanticsLabel('Read aloud'), findsNothing);

        // Beginner <-> Advanced toggle.
        expect(find.textContaining('spinning magnetic field'), findsOneWidget);
        await tester.tap(find.text('Advanced'));
        await tester.pumpAndSettle();
        expect(find.textContaining('120-degree phase-shifted'), findsOneWidget);

        // Parts tab shows ALL parts in both Light & Dark.
        await tester.ensureVisible(find.text('Parts'));
        await tester.tap(find.text('Parts'));
        await tester.pumpAndSettle();
        expect(find.text('1. Stator Windings'), findsOneWidget);
        expect(find.text('2. Squirrel-Cage Rotor'), findsOneWidget);

        // Uses tab.
        await tester.ensureVisible(find.text('Uses'));
        await tester.tap(find.text('Uses'));
        await tester.pumpAndSettle();
        expect(find.text('Industrial centrifugal pumps'), findsOneWidget);

        // Safety tab.
        await tester.ensureVisible(find.text('Safety'));
        await tester.tap(find.text('Safety'));
        await tester.pumpAndSettle();
        expect(
          find.textContaining('Isolate and lock out power'),
          findsOneWidget,
        );
        expect(
          find.textContaining('Always verify all safety steps with an instructor'),
          findsOneWidget,
        );

        // "Not this?" bottom sheet shows alternatives + retake.
        await tester.ensureVisible(find.text('Not this?'));
        await tester.tap(find.text('Not this?'));
        await tester.pumpAndSettle();
        expect(find.text('Single-Phase Induction Motor'), findsOneWidget);
        expect(find.text('Retake photo'), findsOneWidget);
        expect(tester.takeException(), isNull);
      },
    );
  }
}
