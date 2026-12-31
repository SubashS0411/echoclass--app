import 'dart:io';

import 'package:echoclass/core/theme/app_theme.dart';
import 'package:echoclass/features/home/application/home_controller.dart';
import 'package:echoclass/features/home/presentation/home_screen.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:google_fonts/google_fonts.dart';

import '../fixtures/dashboard_fixtures.dart';

Future<void> _loadTestFonts() async {
  GoogleFonts.config.allowRuntimeFetching = false;

  // Load static Plus Jakarta Sans weights directly from bundled assets/fonts/.
  final families = {
    'PlusJakartaSans-Regular': 'assets/fonts/PlusJakartaSans-Regular.ttf',
    'PlusJakartaSans-SemiBold': 'assets/fonts/PlusJakartaSans-SemiBold.ttf',
    'PlusJakartaSans-Bold': 'assets/fonts/PlusJakartaSans-Bold.ttf',
  };
  for (final entry in families.entries) {
    final bytes = await File(entry.value).readAsBytes();
    final loader = FontLoader(entry.key)
      ..addFont(Future.value(ByteData.sublistView(bytes)));
    await loader.load();
  }

  final symbolsPath =
      '${Platform.environment['LOCALAPPDATA']}/Pub/Cache/hosted/pub.dev/material_symbols_icons-4.2960.0/lib/fonts/MaterialSymbolsOutlined.ttf';
  final symbolsFile = File(symbolsPath);
  if (symbolsFile.existsSync()) {
    final symBytes = await symbolsFile.readAsBytes();
    final symLoader = FontLoader(
      'packages/material_symbols_icons/MaterialSymbolsOutlined',
    )..addFont(Future.value(ByteData.sublistView(symBytes)));
    await symLoader.load();
  }
}

void main() {
  setUpAll(() async {
    TestWidgetsFlutterBinding.ensureInitialized();
    await _loadTestFonts();
  });

  Future<void> pumpFixtureHome(
    WidgetTester tester, {
    required ThemeData theme,
    required Size size,
  }) async {
    tester.view.physicalSize = size;
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);

    final user = DashboardFixtures.stitchUser();
    final scans = DashboardFixtures.stitchScans();

    await tester.pumpWidget(
      ProviderScope(
        overrides: [
          dashboardUserProvider.overrideWithValue(user),
          continueLearningProvider
              .overrideWithValue(DashboardFixtures.stitchContinueLearning()),
          dashboardScansProvider.overrideWithValue(scans),
        ],
        child: MaterialApp(
          debugShowCheckedModeBanner: false,
          theme: theme,
          home: const HomeScreen(greetingOverride: 'Good morning,'),
        ),
      ),
    );

    // Give MemoryImage decoders a few real frames to complete.
    await tester.runAsync(() => Future<void>.delayed(const Duration(milliseconds: 200)));
    await tester.pump();
    await tester.runAsync(() => Future<void>.delayed(const Duration(milliseconds: 200)));
    await tester.pumpAndSettle();
  }

  testWidgets('Home Light golden (390x970)', (tester) async {
    debugDisableShadows = false;
    try {
      await pumpFixtureHome(
        tester,
        theme: AppTheme.lightTheme,
        size: const Size(390, 970),
      );
      await expectLater(
        find.byType(MaterialApp),
        matchesGoldenFile('goldens/home_light_390x970.png'),
      );
    } finally {
      debugDisableShadows = true;
    }
  });

  testWidgets('Home Dark golden (390x976)', (tester) async {
    debugDisableShadows = false;
    try {
      await pumpFixtureHome(
        tester,
        theme: AppTheme.darkTheme,
        size: const Size(390, 976),
      );
      await expectLater(
        find.byType(MaterialApp),
        matchesGoldenFile('goldens/home_dark_390x976.png'),
      );
    } finally {
      debugDisableShadows = true;
    }
  });
}
