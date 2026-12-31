import 'dart:async';

import 'package:echoclass/core/errors/app_exception.dart';
import 'package:echoclass/core/models/scanned_object.dart';
import 'package:echoclass/features/analyzing/application/analysis_controller.dart';
import 'package:echoclass/features/analyzing/data/scan_repository.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';

import '../fixtures/vision_response_fixtures.dart';

class _MockScanRepository extends Mock implements ScanRepository {}

void main() {
  late _MockScanRepository repo;
  late ProviderContainer container;

  setUp(() {
    repo = _MockScanRepository();
    container = ProviderContainer(
      overrides: [scanRepositoryProvider.overrideWithValue(repo)],
    );
  });

  tearDown(() {
    container.dispose();
  });

  test('succeeds, stores result, and tracks average response time', () async {
    when(
      () => repo.analyzeLocalPhoto(
        localPhotoPath: '/scans/a.jpg',
        hintName: any(named: 'hintName'),
      ),
    ).thenAnswer(
      (_) async => VisionResponseFixtures.sampleHighObject(
        localPhotoPath: '/scans/a.jpg',
        analysisDurationMs: 1000,
      ),
    );

    await container
        .read(analysisControllerProvider.notifier)
        .analyzePhoto('/scans/a.jpg');

    var state = container.read(analysisControllerProvider);
    expect(state.status, AnalysisStatus.succeeded);
    expect(state.result?.name, '3-Phase Induction Motor');
    expect(state.averageDurationMs, 1000);

    when(
      () => repo.analyzeLocalPhoto(
        localPhotoPath: '/scans/b.jpg',
        hintName: any(named: 'hintName'),
      ),
    ).thenAnswer(
      (_) async => VisionResponseFixtures.sampleHighObject(
        localPhotoPath: '/scans/b.jpg',
        analysisDurationMs: 2000,
      ),
    );

    await container
        .read(analysisControllerProvider.notifier)
        .analyzePhoto('/scans/b.jpg');
    state = container.read(analysisControllerProvider);
    expect(state.averageDurationMs, 1500);
  });

  test('retrySamePhoto reuses the exact same local photo path', () async {
    const path = '/scans/retry_me.jpg';
    var attempts = 0;

    when(
      () => repo.analyzeLocalPhoto(
        localPhotoPath: path,
        hintName: any(named: 'hintName'),
      ),
    ).thenAnswer((_) async {
      attempts++;
      if (attempts == 1) {
        throw const AppException(
          kind: AppFailureKind.timeout,
          title: 'Timed out',
          message: 'Retry',
        );
      }
      return VisionResponseFixtures.sampleHighObject(localPhotoPath: path);
    });

    final notifier = container.read(analysisControllerProvider.notifier);
    await notifier.analyzePhoto(path);
    expect(
      container.read(analysisControllerProvider).status,
      AnalysisStatus.error,
    );
    expect(
      container.read(analysisControllerProvider).failure?.kind,
      AppFailureKind.timeout,
    );

    await notifier.retrySamePhoto();
    expect(
      container.read(analysisControllerProvider).status,
      AnalysisStatus.succeeded,
    );
    expect(attempts, 2);
    verify(
      () => repo.analyzeLocalPhoto(localPhotoPath: path, hintName: null),
    ).called(2);
  });

  test('routes unrecognised and low confidence to dedicated states', () async {
    when(
      () => repo.analyzeLocalPhoto(
        localPhotoPath: '/scans/u.jpg',
        hintName: any(named: 'hintName'),
      ),
    ).thenAnswer(
      (_) async => ScannedObject.fromVisionJson(
        const {
          'identified': false,
          'name': '',
          'confidence': 'low',
          'alternatives': ['Relay'],
          'beginnerExplanation': '',
          'advancedExplanation': '',
          'parts': <Object?>[],
          'uses': <Object?>[],
          'safetyNotes': <Object?>[],
        },
        localPhotoPath: '/scans/u.jpg',
        analysisDurationMs: 800,
      ),
    );

    final notifier = container.read(analysisControllerProvider.notifier);
    await notifier.analyzePhoto('/scans/u.jpg');
    expect(
      container.read(analysisControllerProvider).status,
      AnalysisStatus.unrecognised,
    );
    expect(
      container.read(analysisControllerProvider).failure?.alternatives,
      ['Relay'],
    );
  });

  test('cancel ignores late completion from in-flight request', () async {
    final completer = Completer<ScannedObject>();
    when(
      () => repo.analyzeLocalPhoto(
        localPhotoPath: '/scans/slow.jpg',
        hintName: any(named: 'hintName'),
      ),
    ).thenAnswer((_) => completer.future);

    final notifier = container.read(analysisControllerProvider.notifier);
    final future = notifier.analyzePhoto('/scans/slow.jpg');
    notifier.cancel();
    expect(
      container.read(analysisControllerProvider).status,
      AnalysisStatus.cancelled,
    );

    completer.complete(
      VisionResponseFixtures.sampleHighObject(localPhotoPath: '/scans/slow.jpg'),
    );
    await future;

    expect(
      container.read(analysisControllerProvider).status,
      AnalysisStatus.cancelled,
    );
    expect(container.read(analysisControllerProvider).result, isNull);
  });
}
