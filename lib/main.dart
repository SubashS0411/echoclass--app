import 'dart:developer' as developer;

import 'package:firebase_app_check/firebase_app_check.dart';
import 'package:firebase_core/firebase_core.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'app.dart';
import 'core/providers/firebase_providers.dart';
import 'core/router/app_routes.dart';
import 'core/widgets/bootstrap_error_app.dart';

void main() {
  WidgetsFlutterBinding.ensureInitialized();

  FlutterError.onError = (details) {
    FlutterError.presentError(details);
    developer.log(
      details.exceptionAsString(),
      name: 'EchoClass.FlutterError',
      stackTrace: details.stack,
    );
  };

  PlatformDispatcher.instance.onError = (error, stack) {
    developer.log(
      error.toString(),
      name: 'EchoClass.PlatformError',
      error: error,
      stackTrace: stack,
    );
    return true;
  };

  _startApp();
}

Future<void> _startApp() async {
  try {
    // Reads real Android Firebase config (google-services.json via Gradle).
    // After running `flutterfire configure --platforms=android`, pass
    // `options: DefaultFirebaseOptions.currentPlatform` from firebase_options.dart.
    final app = await Firebase.initializeApp();
    developer.log(
      'Firebase initialized: ${app.name} (projectId=${app.options.projectId})',
      name: 'EchoClass.Bootstrap',
    );

    await FirebaseAppCheck.instance.activate(
      providerAndroid: kDebugMode
          ? const AndroidDebugProvider()
          : const AndroidPlayIntegrityProvider(),
    );

    var appCheckStatus = 'Activated';
    if (kDebugMode) {
      final sw = Stopwatch()..start();
      try {
        final token = await FirebaseAppCheck.instance.getToken();
        sw.stop();
        appCheckStatus = token == null ? 'Pending token' : 'Token ready';
        debugPrint(
          '[EchoClass.AppCheck] getToken done in ${sw.elapsedMilliseconds}ms '
          '(received=${token != null})',
        );
      } catch (e, stack) {
        sw.stop();
        appCheckStatus = 'Debug token not yet registered';
        debugPrint(
          '[EchoClass.AppCheck] getToken failed in ${sw.elapsedMilliseconds}ms: $e',
        );
        developer.log(
          'App Check activated, awaiting registered debug token: $e',
          name: 'EchoClass.AppCheck',
          stackTrace: stack,
        );
      }
    }

    final prefs = await SharedPreferences.getInstance();

    runApp(
      ProviderScope(
        overrides: [
          sharedPreferencesProvider.overrideWithValue(prefs),
        ],
        child: EchoClassApp(
          appCheckStatus: appCheckStatus,
          initialLocation: AppRoutes.camera,
        ),
      ),
    );
  } catch (e, stack) {
    developer.log(
      'Bootstrap failed: $e',
      name: 'EchoClass.Bootstrap',
      error: e,
      stackTrace: stack,
    );

    runApp(
      BootstrapErrorApp(
        message: 'Check your Firebase Android configuration and try again.',
        details: kDebugMode ? e.toString() : null,
        onRetry: _startApp,
      ),
    );
  }
}
