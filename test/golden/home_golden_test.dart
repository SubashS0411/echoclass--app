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

  final jakartaBytes = await File(
    'test/fixtures/fonts/PlusJakartaSans-Regular.ttf',
  ).readAsBytes();
  for (final weight in [
    FontWeight.w400,
    FontWeight.w600,
    FontWeight.w700,
  ]) {
    final family = GoogleFonts.plusJakartaSans(fontWeight: weight).fontFamily;
    if (family != null) {
      final loader = FontLoader(family)
        ..addFont(Future.value(ByteData.sublistView(jakartaBytes)));
      await loader.load();
    }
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

    // Precache local FileImage fixtures so golden PNGs show real thumbnails.
    await tester.runAsync(() async {
      final ctx = tester.element(find.byType(HomeScreen));
      if (user.avatarProvider != null) {
        await precacheImage(user.avatarProvider!, ctx);
      }
      for (final scan in scans) {
        if (scan.imageProvider != null) {
          await precacheImage(scan.imageProvider!, ctx);
        }
      }
    });

    // Keep all 4 recent scans visible (real filter hides non-Machines cards).
    await tester.pumpAndSettle();
  }

  testWidgets('Home Light golden (390x970)', (tester) async {
    await pumpFixtureHome(
      tester,
      theme: AppTheme.lightTheme,
      size: const Size(390, 970),
    );
    await expectLater(
      find.byType(MaterialApp),
      matchesGoldenFile('goldens/home_light_390x970.png'),
    );
  });

  testWidgets('Home Dark golden (390x976)', (tester) async {
    await pumpFixtureHome(
      tester,
      theme: AppTheme.darkTheme,
      size: const Size(390, 976),
    );
    await expectLater(
      find.byType(MaterialApp),
      matchesGoldenFile('goldens/home_dark_390x976.png'),
    );
  });
}
