import 'package:camera/camera.dart';
import 'package:flutter/material.dart';
import 'package:image_picker/image_picker.dart';

import '../../../core/errors/app_exception.dart';

/// Hardware camera and gallery abstraction so tests never touch device plugins.
abstract interface class CameraService {
  bool get isInitialized;
  bool get isFlashOn;

  Future<void> initialize();
  Future<void> toggleFlash();
  Future<String> takePicture();
  Future<String?> pickFromGallery();
  Widget? buildPreview();
  Future<void> dispose();
}

class FlutterCameraService implements CameraService {
  FlutterCameraService({ImagePicker? imagePicker})
      : _imagePicker = imagePicker ?? ImagePicker();

  final ImagePicker _imagePicker;
  CameraController? _controller;
  bool _isFlashOn = false;

  @override
  bool get isInitialized => _controller?.value.isInitialized ?? false;

  @override
  bool get isFlashOn => _isFlashOn;

  @override
  Future<void> initialize() async {
    final existing = _controller;
    if (existing != null && existing.value.isInitialized) return;

    final cameras = await availableCameras();
    if (cameras.isEmpty) {
      throw const AppException(
        kind: AppFailureKind.cameraUnavailable,
        title: 'No camera found',
        message:
            'No camera is available on this device. You can still pick a photo from your gallery.',
      );
    }

    final backCamera = cameras.firstWhere(
      (c) => c.lensDirection == CameraLensDirection.back,
      orElse: () => cameras.first,
    );

    final controller = CameraController(
      backCamera,
      ResolutionPreset.high,
      enableAudio: false,
      imageFormatGroup: ImageFormatGroup.jpeg,
    );

    await controller.initialize();
    await controller.setFlashMode(FlashMode.off);
    _isFlashOn = false;
    _controller = controller;
  }

  @override
  Future<void> toggleFlash() async {
    final controller = _controller;
    if (controller == null || !controller.value.isInitialized) return;
    final nextMode = _isFlashOn ? FlashMode.off : FlashMode.torch;
    await controller.setFlashMode(nextMode);
    _isFlashOn = !_isFlashOn;
  }

  @override
  Future<String> takePicture() async {
    final controller = _controller;
    if (controller == null || !controller.value.isInitialized) {
      throw const AppException(
        kind: AppFailureKind.cameraUnavailable,
        title: 'Camera not ready',
        message: 'Wait for the camera to finish starting, then try again.',
      );
    }
    if (controller.value.isTakingPicture) {
      throw const AppException(
        kind: AppFailureKind.cameraUnavailable,
        title: 'Capture in progress',
        message: 'Please wait a moment for the current capture to finish.',
      );
    }
    final file = await controller.takePicture();
    return file.path;
  }

  @override
  Future<String?> pickFromGallery() async {
    final picked = await _imagePicker.pickImage(source: ImageSource.gallery);
    return picked?.path;
  }

  @override
  Widget? buildPreview() {
    final controller = _controller;
    if (controller == null || !controller.value.isInitialized) return null;
    return CameraPreview(controller);
  }

  @override
  Future<void> dispose() async {
    final controller = _controller;
    _controller = null;
    _isFlashOn = false;
    if (controller != null) {
      await controller.dispose();
    }
  }
}
