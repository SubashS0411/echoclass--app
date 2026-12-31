import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import 'core/providers/firebase_providers.dart';
import 'core/theme/app_theme.dart';
import 'features/dev_preview/presentation/component_preview_screen.dart';
import 'features/home/presentation/home_screen.dart';

/// Root EchoClass app widget.
///
/// Serves the Dashboard at `/` and a debug-only Phase 2 showcase at `/preview`.
class EchoClassApp extends ConsumerStatefulWidget {
  const EchoClassApp({
    super.key,
    this.appCheckStatus = 'Activated',
    this.initialLocation = '/',
  });

  final String appCheckStatus;
  final String initialLocation;

  @override
  ConsumerState<EchoClassApp> createState() => _EchoClassAppState();
}

class _EchoClassAppState extends ConsumerState<EchoClassApp> {
  late final GoRouter _router;

  @override
  void initState() {
    super.initState();
    _router = GoRouter(
      initialLocation: widget.initialLocation,
      routes: [
        GoRoute(
          path: '/',
          builder: (context, state) => const HomeScreen(),
        ),
        if (kDebugMode)
          GoRoute(
            path: '/preview',
            builder: (context, state) => const ComponentPreviewScreen(),
          ),
      ],
    );
  }

  @override
  void dispose() {
    _router.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final themeMode = ref.watch(prefsServiceProvider).themeMode;

    return MaterialApp.router(
      title: 'EchoClass',
      debugShowCheckedModeBanner: false,
      themeMode: themeMode,
      theme: AppTheme.lightTheme,
      darkTheme: AppTheme.darkTheme,
      routerConfig: _router,
    );
  }
}
