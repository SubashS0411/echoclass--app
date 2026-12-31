import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/errors/app_exception.dart';
import '../../../core/providers/firebase_providers.dart';
import '../../../core/services/permission_service.dart';
import '../../../core/utils/image_utils.dart';
import '../../analyzing/data/scan_repository.dart';
import '../data/camera_service.dart';

enum CameraSessionStatus {
  loading,
  ready,
  permissionDenied,
  permissionPermanentlyDenied,
  unavailable,
}

class CameraSessionState {
  const CameraSessionState({
    this.status = CameraSessionStatus.loading,
    this.isFlashOn = false,
    this.isCapturing = false,
    this.errorMessage,
  });

  final CameraSessionStatus status;
  final bool isFlashOn;
  final bool isCapturing;
  final String? errorMessage;

  CameraSessionState copyWith({
    CameraSessionStatus? status,
    bool? isFlashOn,
    bool? isCapturing,
    String? errorMessage,
    bool clearError = false,
  }) {
    return CameraSessionState(
      status: status ?? this.status,
      isFlashOn: isFlashOn ?? this.isFlashOn,
      isCapturing: isCapturing ?? this.isCapturing,
      errorMessage: clearError ? null : (errorMessage ?? this.errorMessage),
    );
  }
}

/// Manages camera permissions, hardware lifecycle, flash, capture/gallery
/// selection, compression, and local photo persistence.
class CameraSessionController extends Notifier<CameraSessionState> {
  bool _disposed = false;

  @override
  CameraSessionState build() {
    _disposed = false;
    final camera = ref.read(cameraServiceProvider);
    ref.onDispose(() {
      _disposed = true;
      camera.dispose();
    });
    return const CameraSessionState();
  }

  bool get hasAcceptedAiPhotoConsent =>
      ref.read(prefsServiceProvider).hasAcceptedAiPhotoConsent;

  Future<void> acceptAiPhotoConsent() async {
    await ref.read(prefsServiceProvider).setHasAcceptedAiPhotoConsent(true);
  }

  Future<void> initialize({bool requestPermission = true}) async {
    state = state.copyWith(
      status: CameraSessionStatus.loading,
      clearError: true,
    );

    final permissions = ref.read(permissionServiceProvider);
    var access = await permissions.checkCamera();
    if (access == CameraAccessStatus.denied && requestPermission) {
      access = await permissions.requestCamera();
    }

    if (_disposed) return;

    if (access == CameraAccessStatus.permanentlyDenied) {
      state = state.copyWith(
        status: CameraSessionStatus.permissionPermanentlyDenied,
      );
      return;
    }

    if (access == CameraAccessStatus.denied) {
      state = state.copyWith(
        status: CameraSessionStatus.permissionDenied,
      );
      return;
    }

    try {
      final camera = ref.read(cameraServiceProvider);
      await camera.initialize();
      if (_disposed) return;
      state = state.copyWith(
        status: CameraSessionStatus.ready,
        isFlashOn: camera.isFlashOn,
        clearError: true,
      );
    } on AppException catch (e) {
      if (_disposed) return;
      state = state.copyWith(
        status: CameraSessionStatus.unavailable,
        errorMessage: e.message,
      );
    } catch (_) {
      if (_disposed) return;
      state = state.copyWith(
        status: CameraSessionStatus.unavailable,
        errorMessage:
            'Could not start the camera preview. You can retry or pick a photo from your gallery.',
      );
    }
  }

  Future<void> openAppSettings() async {
    await ref.read(permissionServiceProvider).openSettings();
  }

  Future<void> toggleFlash() async {
    if (state.status != CameraSessionStatus.ready) return;
    try {
      final camera = ref.read(cameraServiceProvider);
      await camera.toggleFlash();
      if (_disposed) return;
      state = state.copyWith(isFlashOn: camera.isFlashOn, clearError: true);
    } catch (_) {
      if (_disposed) return;
      state = state.copyWith(
        errorMessage: 'Flash is not available on this device.',
      );
    }
  }

  /// Captures a photo, compresses it, stores it on-device, and returns the
  /// local compressed JPEG path (or `null` on failure).
  Future<String?> captureAndPreparePhoto() async {
    if (state.isCapturing || state.status != CameraSessionStatus.ready) {
      return null;
    }
    state = state.copyWith(isCapturing: true, clearError: true);
    try {
      final rawPath = await ref.read(cameraServiceProvider).takePicture();
      return await _compressAndPersist(rawPath);
    } on AppException catch (e) {
      if (!_disposed) {
        state = state.copyWith(isCapturing: false, errorMessage: e.message);
      }
      return null;
    } catch (_) {
      if (!_disposed) {
        state = state.copyWith(
          isCapturing: false,
          errorMessage: 'Could not capture the photo. Please try again.',
        );
      }
      return null;
    }
  }

  /// Picks a photo from the Android system gallery, compresses it, and saves
  /// it locally. Returns `null` if cancelled or failed.
  Future<String?> pickAndPrepareGalleryPhoto() async {
    if (state.isCapturing) return null;
    state = state.copyWith(isCapturing: true, clearError: true);
    try {
      final rawPath = await ref.read(cameraServiceProvider).pickFromGallery();
      if (rawPath == null || rawPath.isEmpty) {
        if (!_disposed) {
          state = state.copyWith(isCapturing: false);
        }
        return null;
      }
      return await _compressAndPersist(rawPath);
    } on AppException catch (e) {
      if (!_disposed) {
        state = state.copyWith(isCapturing: false, errorMessage: e.message);
      }
      return null;
    } catch (_) {
      if (!_disposed) {
        state = state.copyWith(
          isCapturing: false,
          errorMessage: 'Could not open that photo. Please try another one.',
        );
      }
      return null;
    }
  }

  Future<String> _compressAndPersist(String rawPath) async {
    final compressed =
        await ref.read(imageCompressorProvider).compressFile(rawPath);
    final savedPath =
        await ref.read(localPhotoStoreProvider).saveCompressedJpeg(compressed);
    if (!_disposed) {
      state = state.copyWith(isCapturing: false, clearError: true);
    }
    return savedPath;
  }

  void clearError() {
    state = state.copyWith(clearError: true);
  }
}

final permissionServiceProvider = Provider<PermissionService>((ref) {
  return const FlutterPermissionService();
});

final imageCompressorProvider = Provider<ImageCompressor>((ref) {
  return const FlutterImageCompressor();
});

final cameraServiceProvider = Provider<CameraService>((ref) {
  return FlutterCameraService();
});

final cameraSessionControllerProvider =
    NotifierProvider<CameraSessionController, CameraSessionState>(
  CameraSessionController.new,
);
