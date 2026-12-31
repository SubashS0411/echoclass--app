import 'dart:typed_data';

import 'package:echoclass/core/providers/firebase_providers.dart';
import 'package:echoclass/core/services/local_photo_service.dart';
import 'package:echoclass/core/services/permission_service.dart';
import 'package:echoclass/core/utils/image_utils.dart';
import 'package:echoclass/features/analyzing/data/scan_repository.dart';
import 'package:echoclass/features/camera/application/camera_session_controller.dart';
import 'package:echoclass/features/camera/data/camera_service.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';
import 'package:shared_preferences/shared_preferences.dart';

class _MockPermissionService extends Mock implements PermissionService {}

class _MockCameraService extends Mock implements CameraService {}

class _MockImageCompressor extends Mock implements ImageCompressor {}

class _MockLocalPhotoStore extends Mock implements LocalPhotoStore {}

void main() {
  setUpAll(() {
    registerFallbackValue(Uint8List(0));
  });

  late _MockPermissionService permissions;
  late _MockCameraService camera;
  late _MockImageCompressor compressor;
  late _MockLocalPhotoStore store;
  late ProviderContainer container;

  setUp(() async {
    SharedPreferences.setMockInitialValues({});
    final prefs = await SharedPreferences.getInstance();

    permissions = _MockPermissionService();
    camera = _MockCameraService();
    compressor = _MockImageCompressor();
    store = _MockLocalPhotoStore();

    when(() => camera.dispose()).thenAnswer((_) async {});
    when(() => camera.isFlashOn).thenReturn(false);

    container = ProviderContainer(
      overrides: [
        sharedPreferencesProvider.overrideWithValue(prefs),
        permissionServiceProvider.overrideWithValue(permissions),
        cameraServiceProvider.overrideWithValue(camera),
        imageCompressorProvider.overrideWithValue(compressor),
        localPhotoStoreProvider.overrideWithValue(store),
      ],
    );
  });

  tearDown(() => container.dispose());

  test('sets permissionDenied when user declines camera access', () async {
    when(() => permissions.checkCamera())
        .thenAnswer((_) async => CameraAccessStatus.denied);
    when(() => permissions.requestCamera())
        .thenAnswer((_) async => CameraAccessStatus.denied);

    await container.read(cameraSessionControllerProvider.notifier).initialize();
    expect(
      container.read(cameraSessionControllerProvider).status,
      CameraSessionStatus.permissionDenied,
    );
  });

  test('sets permissionPermanentlyDenied when blocked in settings', () async {
    when(() => permissions.checkCamera())
        .thenAnswer((_) async => CameraAccessStatus.permanentlyDenied);

    await container.read(cameraSessionControllerProvider.notifier).initialize();
    expect(
      container.read(cameraSessionControllerProvider).status,
      CameraSessionStatus.permissionPermanentlyDenied,
    );
  });

  test('compresses and persists captured photo locally', () async {
    when(() => permissions.checkCamera())
        .thenAnswer((_) async => CameraAccessStatus.granted);
    when(() => camera.initialize()).thenAnswer((_) async {});
    when(() => camera.takePicture()).thenAnswer((_) async => '/tmp/raw.jpg');
    when(() => compressor.compressFile('/tmp/raw.jpg'))
        .thenAnswer((_) async => Uint8List.fromList([1, 2, 3]));
    when(() => store.saveCompressedJpeg(any()))
        .thenAnswer((_) async => '/docs/scans/compressed.jpg');

    final notifier = container.read(cameraSessionControllerProvider.notifier);
    await notifier.initialize();
    final saved = await notifier.captureAndPreparePhoto();

    expect(saved, '/docs/scans/compressed.jpg');
    verify(() => compressor.compressFile('/tmp/raw.jpg')).called(1);
    verify(() => store.saveCompressedJpeg(any())).called(1);
  });

  test('persists AI photo consent flag', () async {
    final notifier = container.read(cameraSessionControllerProvider.notifier);
    expect(notifier.hasAcceptedAiPhotoConsent, isFalse);
    await notifier.acceptAiPhotoConsent();
    expect(notifier.hasAcceptedAiPhotoConsent, isTrue);
  });
}
