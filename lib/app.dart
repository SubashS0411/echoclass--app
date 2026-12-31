import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import 'core/providers/firebase_providers.dart';
import 'core/theme/app_theme.dart';
import 'features/home/presentation/home_screen.dart';

/// Root EchoClass app widget.
///
/// Renders the Dashboard (`HomeScreen` — Stitch `3. Home` / `3b. Home (Dark)`)
/// using the full Material 3 Stitch theme. Unbuilt routes show concise notices
/// until their respective phases land.
class EchoClassApp extends ConsumerStatefulWidget {
  const EchoClassApp({
    super.key,
    this.appCheckStatus = 'Activated',
  });

  final String appCheckStatus;

  @override
  ConsumerState<EchoClassApp> createState() => _EchoClassAppState();
}

class _EchoClassAppState extends ConsumerState<EchoClassApp> {
  late final GoRouter _router;

  @override
  void initState() {
    super.initState();
    _router = GoRouter(
      routes: [
        GoRoute(
          path: '/',
          builder: (context, state) => const HomeScreen(),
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
