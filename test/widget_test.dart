import 'package:echoclass/app.dart';
import 'package:echoclass/core/constants/app_assets.dart';
import 'package:echoclass/core/providers/firebase_providers.dart';
import 'package:echoclass/core/router/app_routes.dart';
import 'package:echoclass/core/services/permission_service.dart';
import 'package:echoclass/features/camera/application/camera_session_controller.dart';
import 'package:echoclass/features/camera/data/camera_service.dart';
import 'package:echoclass/features/camera/presentation/camera_screen.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';
import 'package:shared_preferences/shared_preferences.dart';

class _MockPermissionService extends Mock implements PermissionService {}

class _MockCameraService extends Mock implements CameraService {}

void main() {
  testWidgets('EchoClassApp opens on CameraScreen by default', (tester) async {
    tester.view.physicalSize = const Size(390, 884);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);

    final permissions = _MockPermissionService();
    final camera = _MockCameraService();
    when(() => permissions.checkCamera())
        .thenAnswer((_) async => CameraAccessStatus.granted);
    when(() => camera.initialize()).thenAnswer((_) async {});
    when(() => camera.isFlashOn).thenReturn(false);
    when(() => camera.isInitialized).thenReturn(true);
    when(() => camera.buildPreview()).thenReturn(const SizedBox.shrink());
    when(() => camera.dispose()).thenAnswer((_) async {});

    SharedPreferences.setMockInitialValues({});
    final prefs = await SharedPreferences.getInstance();

    await tester.pumpWidget(
      ProviderScope(
        overrides: [
          sharedPreferencesProvider.overrideWithValue(prefs),
          permissionServiceProvider.overrideWithValue(permissions),
          cameraServiceProvider.overrideWithValue(camera),
        ],
        child: const EchoClassApp(),
      ),
    );
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 100));

    expect(find.byType(CameraScreen), findsOneWidget);
    expect(find.text('Keep the object inside the frame'), findsOneWidget);
  });

  testWidgets('EchoClassApp renders Home Dashboard at /home', (tester) async {
    tester.view.physicalSize = const Size(390, 884);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);

    SharedPreferences.setMockInitialValues({});
    final prefs = await SharedPreferences.getInstance();

    await tester.pumpWidget(
      ProviderScope(
        overrides: [
          sharedPreferencesProvider.overrideWithValue(prefs),
        ],
        child: const EchoClassApp(initialLocation: AppRoutes.home),
      ),
    );
    await tester.pumpAndSettle();

    expect(find.text('Scan an object'), findsAtLeastNWidgets(1));
    expect(find.text('Recent scans'), findsOneWidget);
    expect(find.text('Home'), findsOneWidget);
    expect(find.text('Notebook'), findsOneWidget);
    expect(find.text('Quiz'), findsOneWidget);
    expect(find.text('Profile'), findsOneWidget);
  });

  test('bundled Onboarding hero asset loads from rootBundle', () async {
    TestWidgetsFlutterBinding.ensureInitialized();
    final data = await rootBundle.load(AppAssets.motor3dLavender);
    expect(data.lengthInBytes, greaterThan(0));
  });
}
