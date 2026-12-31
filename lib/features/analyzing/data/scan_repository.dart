import 'package:flutter/foundation.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/errors/app_exception.dart';
import '../../../core/errors/failure_mapper.dart';
import '../../../core/models/scanned_object.dart';
import '../../../core/providers/connectivity_provider.dart';
import '../../../core/providers/firebase_providers.dart';
import '../../../core/services/local_photo_service.dart';
import 'gemini_vision_service.dart';

/// Coordinates connectivity check, local compressed-photo loading, Gemini call,
/// and error mapping. Kept separate from UI and Riverpod controller logic.
class ScanRepository {
  ScanRepository({
    required ConnectivityChecker connectivityChecker,
    required LocalPhotoStore localPhotoStore,
    required VisionAnalysisService visionService,
  })  : _connectivityChecker = connectivityChecker,
        _localPhotoStore = localPhotoStore,
        _visionService = visionService;

  final ConnectivityChecker _connectivityChecker;
  final LocalPhotoStore _localPhotoStore;
  final VisionAnalysisService _visionService;

  Future<ScannedObject> analyzeLocalPhoto({
    required String localPhotoPath,
    String? hintName,
  }) async {
    final online = await _connectivityChecker.hasConnection();
    if (!online) {
      throw const AppException(
        kind: AppFailureKind.offline,
        title: 'You are offline',
        message:
            'Connect to Wi-Fi or mobile data to run AI scans. Your photo is still saved.',
      );
    }

    try {
      final exists = await _localPhotoStore.exists(localPhotoPath);
      if (!exists) {
        throw const AppException(
          kind: AppFailureKind.galleryFailed,
          title: 'Photo unavailable',
          message:
              'The saved photo could not be found on this device. Please retake or pick another photo.',
        );
      }

      final bytes = await _localPhotoStore.readBytes(localPhotoPath);
      if (kDebugMode) {
        debugPrint(
          '[EchoClass.Scan] Sending photo bytes=${bytes.length} path=$localPhotoPath hint=$hintName',
        );
      }
      return await _visionService.analyzeImage(
        jpegBytes: bytes,
        localPhotoPath: localPhotoPath,
        hintName: hintName,
      );
    } catch (error) {
      final mapped = FailureMapper.map(error);
      if (kDebugMode) {
        debugPrint(
          '[EchoClass.Scan] Failed kind=${mapped.kind} rawType=${error.runtimeType} raw=$error',
        );
      }
      throw mapped;
    }
  }
}

final localPhotoStoreProvider = Provider<LocalPhotoStore>((ref) {
  return const LocalPhotoService();
});

final visionAnalysisServiceProvider = Provider<VisionAnalysisService>((ref) {
  return GeminiVisionService(ref.watch(firebaseAiProvider));
});

final scanRepositoryProvider = Provider<ScanRepository>((ref) {
  return ScanRepository(
    connectivityChecker: ref.watch(connectivityCheckerProvider),
    localPhotoStore: ref.watch(localPhotoStoreProvider),
    visionService: ref.watch(visionAnalysisServiceProvider),
  );
});
