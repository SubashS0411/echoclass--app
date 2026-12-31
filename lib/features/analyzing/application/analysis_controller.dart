import 'dart:async';
import 'dart:developer' as developer;

import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/errors/app_exception.dart';
import '../../../core/errors/failure_mapper.dart';
import '../../../core/models/confidence_level.dart';
import '../../../core/models/scanned_object.dart';
import '../data/scan_repository.dart';

enum AnalysisStep { identifying, findingParts, writingExplanation }

enum AnalysisStatus {
  idle,
  analyzing,
  succeeded,
  unrecognised,
  lowConfidence,
  error,
  cancelled,
}

class AnalysisState {
  const AnalysisState({
    this.status = AnalysisStatus.idle,
    this.step = AnalysisStep.identifying,
    this.localPhotoPath,
    this.hintName,
    this.result,
    this.failure,
    this.recentDurationsMs = const [],
  });

  final AnalysisStatus status;
  final AnalysisStep step;
  final String? localPhotoPath;
  final String? hintName;
  final ScannedObject? result;
  final AppException? failure;
  final List<int> recentDurationsMs;

  double get progress => switch (step) {
        AnalysisStep.identifying => 0.33,
        AnalysisStep.findingParts => 0.66,
        AnalysisStep.writingExplanation => 0.9,
      };

  int get stepNumber => switch (step) {
        AnalysisStep.identifying => 1,
        AnalysisStep.findingParts => 2,
        AnalysisStep.writingExplanation => 3,
      };

  double? get averageDurationMs {
    if (recentDurationsMs.isEmpty) return null;
    final total = recentDurationsMs.fold<int>(0, (sum, v) => sum + v);
    return total / recentDurationsMs.length;
  }

  AnalysisState copyWith({
    AnalysisStatus? status,
    AnalysisStep? step,
    String? localPhotoPath,
    String? hintName,
    bool clearHint = false,
    ScannedObject? result,
    bool clearResult = false,
    AppException? failure,
    bool clearFailure = false,
    List<int>? recentDurationsMs,
  }) {
    return AnalysisState(
      status: status ?? this.status,
      step: step ?? this.step,
      localPhotoPath: localPhotoPath ?? this.localPhotoPath,
      hintName: clearHint ? null : (hintName ?? this.hintName),
      result: clearResult ? null : (result ?? this.result),
      failure: clearFailure ? null : (failure ?? this.failure),
      recentDurationsMs: recentDurationsMs ?? this.recentDurationsMs,
    );
  }
}

/// Manages active photo analysis, step transitions, cancellation safety, and
/// retrying with the exact same local photo.
class AnalysisController extends Notifier<AnalysisState> {
  int _activeRequestId = 0;
  Timer? _stepTimer1;
  Timer? _stepTimer2;

  @override
  AnalysisState build() {
    ref.onDispose(_cancelTimers);
    return const AnalysisState();
  }

  void _cancelTimers() {
    _stepTimer1?.cancel();
    _stepTimer2?.cancel();
    _stepTimer1 = null;
    _stepTimer2 = null;
  }

  Future<void> analyzePhoto(
    String localPhotoPath, {
    String? hintName,
  }) async {
    final requestId = ++_activeRequestId;
    _cancelTimers();

    state = state.copyWith(
      status: AnalysisStatus.analyzing,
      step: AnalysisStep.identifying,
      localPhotoPath: localPhotoPath,
      hintName: hintName,
      clearHint: hintName == null,
      clearResult: true,
      clearFailure: true,
    );

    _stepTimer1 = Timer(const Duration(milliseconds: 1400), () {
      if (requestId == _activeRequestId &&
          state.status == AnalysisStatus.analyzing) {
        state = state.copyWith(step: AnalysisStep.findingParts);
      }
    });
    _stepTimer2 = Timer(const Duration(milliseconds: 3500), () {
      if (requestId == _activeRequestId &&
          state.status == AnalysisStatus.analyzing) {
        state = state.copyWith(step: AnalysisStep.writingExplanation);
      }
    });

    try {
      final result = await ref.read(scanRepositoryProvider).analyzeLocalPhoto(
            localPhotoPath: localPhotoPath,
            hintName: hintName,
          );

      if (requestId != _activeRequestId) {
        return; // Ignore late completion after Cancel or new scan.
      }
      _cancelTimers();

      final updatedDurations = [
        ...state.recentDurationsMs,
        result.analysisDurationMs,
      ];
      final avg = updatedDurations.fold<int>(0, (s, v) => s + v) /
          updatedDurations.length;
      developer.log(
        'Vision latency: ${result.analysisDurationMs}ms '
        '(avg=${avg.toStringAsFixed(0)}ms over ${updatedDurations.length} scans)',
        name: 'EchoClass.AI',
      );

      if (!result.identified) {
        state = state.copyWith(
          status: AnalysisStatus.unrecognised,
          result: result,
          recentDurationsMs: updatedDurations,
          failure: AppException(
            kind: AppFailureKind.unrecognisedObject,
            title: 'Object not recognised',
            message:
                'We could not clearly recognise an object in this photo. Move closer, improve lighting, and keep one subject inside the brackets.',
            alternatives: result.alternatives,
          ),
        );
        return;
      }

      if (result.confidence == ConfidenceLevel.low) {
        state = state.copyWith(
          status: AnalysisStatus.lowConfidence,
          result: result,
          recentDurationsMs: updatedDurations,
          failure: AppException(
            kind: AppFailureKind.lowConfidence,
            title: 'Hard to identify clearly',
            message:
                'Move closer, improve lighting, and keep the full object inside the cyan brackets.',
            alternatives: result.alternatives,
          ),
        );
        return;
      }

      state = state.copyWith(
        status: AnalysisStatus.succeeded,
        step: AnalysisStep.writingExplanation,
        result: result,
        recentDurationsMs: updatedDurations,
        clearFailure: true,
      );
    } catch (error) {
      if (requestId != _activeRequestId) {
        return;
      }
      _cancelTimers();

      state = state.copyWith(
        status: AnalysisStatus.error,
        failure: FailureMapper.map(error),
      );
    }
  }

  /// Retries analysis reusing the exact same saved local photo.
  Future<void> retrySamePhoto({String? hintName}) async {
    final path = state.localPhotoPath;
    if (path == null || path.isEmpty) return;
    await analyzePhoto(path, hintName: hintName ?? state.hintName);
  }

  /// Cancels waiting for the active request and ignores any late response.
  void cancel() {
    _activeRequestId++;
    _cancelTimers();
    state = state.copyWith(
      status: AnalysisStatus.cancelled,
      clearFailure: true,
    );
  }

  void resetToIdle() {
    _activeRequestId++;
    _cancelTimers();
    state = AnalysisState(recentDurationsMs: state.recentDurationsMs);
  }
}

final analysisControllerProvider =
    NotifierProvider<AnalysisController, AnalysisState>(
  AnalysisController.new,
);
