import 'dart:async';

import 'package:echoclass/core/errors/app_exception.dart';
import 'package:echoclass/core/models/scanned_object.dart';
import 'package:echoclass/core/theme/app_theme.dart';
import 'package:echoclass/features/analyzing/application/analysis_controller.dart';
import 'package:echoclass/features/analyzing/data/scan_repository.dart';
import 'package:echoclass/features/analyzing/presentation/analyzing_screen.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';

class _MockScanRepository extends Mock implements ScanRepository {}

void main() {
  for (final theme in [AppTheme.lightTheme, AppTheme.darkTheme]) {
    final mode = theme.brightness == Brightness.dark ? 'Dark' : 'Light';

    testWidgets(
      'AnalyzingScreen shows progress and cancel without overflow at 320px ($mode)',
      (tester) async {
        tester.view.physicalSize = const Size(320, 640);
        tester.view.devicePixelRatio = 1;
        addTearDown(tester.view.reset);

        final repo = _MockScanRepository();
        final completer = Completer<ScannedObject>();
        when(
          () => repo.analyzeLocalPhoto(
            localPhotoPath: any(named: 'localPhotoPath'),
            hintName: any(named: 'hintName'),
          ),
        ).thenAnswer((_) => completer.future);

        final container = ProviderContainer(
          overrides: [scanRepositoryProvider.overrideWithValue(repo)],
        );
        addTearDown(container.dispose);

        unawaited(
          container
              .read(analysisControllerProvider.notifier)
              .analyzePhoto('/tmp/nonexistent.jpg'),
        );

        await tester.pumpWidget(
          UncontrolledProviderScope(
            container: container,
            child: MaterialApp(
              theme: theme,
              home: const MediaQuery(
                data: MediaQueryData(
                  size: Size(320, 640),
                  disableAnimations: true,
                ),
                child: AnalyzingScreen(),
              ),
            ),
          ),
        );
        await tester.pump();

        expect(find.text('Analyzing object'), findsOneWidget);
        expect(find.text('AI Scanning'), findsOneWidget);
        expect(find.text('Cancel'), findsOneWidget);
        expect(tester.takeException(), isNull);
        container.read(analysisControllerProvider.notifier).cancel();
      },
    );

    testWidgets('AnalyzingScreen renders timeout error with Retry ($mode)',
        (tester) async {
      final repo = _MockScanRepository();
      when(
        () => repo.analyzeLocalPhoto(
          localPhotoPath: '/scans/photo.jpg',
          hintName: any(named: 'hintName'),
        ),
      ).thenThrow(
        const AppException(
          kind: AppFailureKind.timeout,
          title: 'Analysis timed out',
          message: 'Your photo is still saved.',
        ),
      );

      final container = ProviderContainer(
        overrides: [scanRepositoryProvider.overrideWithValue(repo)],
      );
      addTearDown(container.dispose);

      await container
          .read(analysisControllerProvider.notifier)
          .analyzePhoto('/scans/photo.jpg');

      await tester.pumpWidget(
        UncontrolledProviderScope(
          container: container,
          child: MaterialApp(
            theme: theme,
            home: const AnalyzingScreen(),
          ),
        ),
      );
      await tester.pumpAndSettle();

      expect(find.text('Analysis timed out'), findsOneWidget);
      expect(find.text('Retry'), findsOneWidget);
      expect(find.text('Retake photo'), findsOneWidget);

      await tester.tap(find.text('Retry'));
      await tester.pumpAndSettle();
      verify(
        () => repo.analyzeLocalPhoto(
          localPhotoPath: '/scans/photo.jpg',
          hintName: null,
        ),
      ).called(2);
      expect(tester.takeException(), isNull);
    });
  }
}
