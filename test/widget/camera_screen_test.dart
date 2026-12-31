import 'package:echoclass/core/providers/firebase_providers.dart';
import 'package:echoclass/core/services/permission_service.dart';
import 'package:echoclass/core/theme/app_theme.dart';
import 'package:echoclass/features/camera/application/camera_session_controller.dart';
import 'package:echoclass/features/camera/data/camera_service.dart';
import 'package:echoclass/features/camera/presentation/camera_screen.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';
import 'package:shared_preferences/shared_preferences.dart';

class _MockPermissionService extends Mock implements PermissionService {}

class _MockCameraService extends Mock implements CameraService {}

void main() {
  for (final theme in [AppTheme.lightTheme, AppTheme.darkTheme]) {
    final mode = theme.brightness == Brightness.dark ? 'Dark' : 'Light';

    testWidgets(
      'CameraScreen shows consent before first scan and fits 320px ($mode)',
      (tester) async {
        tester.view.physicalSize = const Size(320, 640);
        tester.view.devicePixelRatio = 1;
        addTearDown(tester.view.reset);

        SharedPreferences.setMockInitialValues({});
        final prefs = await SharedPreferences.getInstance();
        final permissions = _MockPermissionService();
        final camera = _MockCameraService();

        when(() => permissions.checkCamera())
            .thenAnswer((_) async => CameraAccessStatus.granted);
        when(() => camera.initialize()).thenAnswer((_) async {});
        when(() => camera.isFlashOn).thenReturn(false);
        when(() => camera.buildPreview()).thenReturn(const SizedBox.shrink());
        when(() => camera.dispose()).thenAnswer((_) async {});

        await tester.pumpWidget(
          ProviderScope(
            overrides: [
              sharedPreferencesProvider.overrideWithValue(prefs),
              permissionServiceProvider.overrideWithValue(permissions),
              cameraServiceProvider.overrideWithValue(camera),
            ],
            child: MaterialApp(
              theme: theme,
              home: const CameraScreen(),
            ),
          ),
        );
        await tester.pump();
        await tester.pump(const Duration(milliseconds: 100));

        expect(find.text('Keep the object inside the frame'), findsOneWidget);
        expect(find.bySemanticsLabel('Scan object'), findsOneWidget);
        expect(tester.takeException(), isNull);

        await tester.tap(find.bySemanticsLabel('Scan object'));
        await tester.pumpAndSettle();

        expect(find.text('Before your first scan'), findsOneWidget);
        expect(find.textContaining('improve its products'), findsOneWidget);

        await tester.tap(find.text('Not now'));
        await tester.pumpAndSettle();
        verifyNever(() => camera.takePicture());
      },
    );

    testWidgets('CameraScreen renders denied recovery state ($mode)',
        (tester) async {
      SharedPreferences.setMockInitialValues({});
      final prefs = await SharedPreferences.getInstance();
      final permissions = _MockPermissionService();
      final camera = _MockCameraService();

      when(() => permissions.checkCamera())
          .thenAnswer((_) async => CameraAccessStatus.permanentlyDenied);
      when(() => camera.dispose()).thenAnswer((_) async {});

      await tester.pumpWidget(
        ProviderScope(
          overrides: [
            sharedPreferencesProvider.overrideWithValue(prefs),
            permissionServiceProvider.overrideWithValue(permissions),
            cameraServiceProvider.overrideWithValue(camera),
          ],
          child: MaterialApp(
            theme: theme,
            home: const CameraScreen(),
          ),
        ),
      );
      await tester.pumpAndSettle();

      expect(find.text('Camera access needed'), findsOneWidget);
      expect(find.text('Open settings'), findsOneWidget);
      expect(find.text('Pick from gallery'), findsOneWidget);
      expect(tester.takeException(), isNull);
    });
  }
}
