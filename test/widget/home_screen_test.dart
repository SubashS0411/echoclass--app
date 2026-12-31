import 'package:echoclass/core/constants/app_categories.dart';
import 'package:echoclass/core/theme/app_theme.dart';
import 'package:echoclass/core/widgets/echo_bottom_nav_dock.dart';
import 'package:echoclass/core/widgets/echo_chip.dart';
import 'package:echoclass/features/home/application/home_controller.dart';
import 'package:echoclass/features/home/domain/dashboard_models.dart';
import 'package:echoclass/features/home/presentation/home_screen.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';

import '../fixtures/dashboard_fixtures.dart';

Widget _wrapHome({
  required ThemeData theme,
  List<Override> overrides = const [],
  VoidCallback? onScanTap,
  VoidCallback? onProfileTap,
  VoidCallback? onSeeAllTap,
  ValueChanged<ContinueLearningItem>? onContinueTap,
  ValueChanged<DashboardScanItem>? onScanItemTap,
  ValueChanged<EchoNavTab>? onNavTabSelected,
}) {
  return ProviderScope(
    overrides: overrides,
    child: MaterialApp(
      theme: theme,
      home: HomeScreen(
        greetingOverride: 'Good morning,',
        onScanTap: onScanTap,
        onProfileTap: onProfileTap,
        onSeeAllTap: onSeeAllTap,
        onContinueTap: onContinueTap,
        onScanItemTap: onScanItemTap,
        onNavTabSelected: onNavTabSelected,
      ),
    ),
  );
}

void main() {
  testWidgets('renders empty live state when no scans exist', (tester) async {
    tester.view.physicalSize = const Size(390, 884);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);

    await tester.pumpWidget(_wrapHome(theme: AppTheme.lightTheme));
    await tester.pumpAndSettle();

    expect(find.text('Welcome'), findsOneWidget);
    expect(find.text('Scan an object'), findsAtLeastNWidgets(1));
    expect(find.text('Continue learning'), findsNothing);
    expect(find.text('No scans yet'), findsOneWidget);
    expect(tester.takeException(), isNull);
  });

  testWidgets('renders all Stitch elements, interactive filters, and callbacks',
      (tester) async {
    tester.view.physicalSize = const Size(390, 970);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);

    var scanCalls = 0;
    var profileCalls = 0;
    var seeAllCalls = 0;
    ContinueLearningItem? continued;
    DashboardScanItem? tappedScan;
    EchoNavTab? navTab;

    await tester.pumpWidget(
      _wrapHome(
        theme: AppTheme.lightTheme,
        overrides: [
          dashboardUserProvider.overrideWithValue(DashboardFixtures.stitchUser()),
          continueLearningProvider
              .overrideWithValue(DashboardFixtures.stitchContinueLearning()),
          dashboardScansProvider
              .overrideWithValue(DashboardFixtures.stitchScans()),
        ],
        onScanTap: () => scanCalls++,
        onProfileTap: () => profileCalls++,
        onSeeAllTap: () => seeAllCalls++,
        onContinueTap: (item) => continued = item,
        onScanItemTap: (item) => tappedScan = item,
        onNavTabSelected: (tab) => navTab = tab,
      ),
    );
    await tester.pumpAndSettle();

    expect(find.text('Good morning,'), findsOneWidget);
    expect(find.text('Aarav Sharma'), findsOneWidget);
    expect(find.text('AI Lens Ready'), findsOneWidget);
    expect(find.text('72%'), findsOneWidget);
    expect(find.text('Induction Motor'), findsOneWidget);
    expect(find.text('Arduino Uno R3'), findsOneWidget);
    expect(find.text('Centrifugal Pump'), findsOneWidget);
    expect(find.text('DSO Oscilloscope'), findsOneWidget);

    // Every filter chip meets >= 48dp touch target.
    for (final chip in ScanCategory.values) {
      final chipFinder = find.widgetWithText(EchoChip, chip.label);
      expect(tester.getSize(chipFinder).height, greaterThanOrEqualTo(48));
    }

    // Category filter works.
    await tester.tap(find.widgetWithText(EchoChip, 'Electronics'));
    await tester.pumpAndSettle();
    expect(find.text('Arduino Uno R3'), findsOneWidget);
    expect(find.text('DSO Oscilloscope'), findsOneWidget);
    expect(find.text('Induction Motor'), findsNothing);

    // Search narrows further, empty filtered state + clear filters.
    await tester.enterText(find.byType(TextField), 'no-match-xyz');
    await tester.pumpAndSettle();
    expect(find.text('No matching scans'), findsOneWidget);
    await tester.tap(find.text('Clear filters'));
    await tester.pumpAndSettle();
    expect(find.text('Induction Motor'), findsOneWidget);

    // Interactive callbacks fire cleanly.
    await tester.tap(find.bySemanticsLabel('Open profile'));
    expect(profileCalls, 1);
    await tester.tap(find.text('See all'));
    expect(seeAllCalls, 1);
    await tester.tap(find.text('3-Phase Induction Motor'));
    expect(continued?.scanId, 'scan-motor');
    await tester.tap(find.text('Induction Motor'));
    expect(tappedScan?.id, 'scan-motor');
    await tester.tap(find.text('Scan an object'));
    expect(scanCalls, 1);
    await tester.tap(find.bySemanticsLabel('Scan object'));
    expect(scanCalls, 2);
    await tester.tap(find.text('Notebook'));
    expect(navTab, EchoNavTab.notebook);

    expect(tester.takeException(), isNull);
  });

  for (final size in const [
    Size(320, 640),
    Size(360, 780),
    Size(390, 970),
    Size(412, 915),
    Size(430, 932),
  ]) {
    testWidgets(
        'renders without overflow at ${size.width.toInt()}x${size.height.toInt()} (Light & Dark)',
        (tester) async {
      addTearDown(tester.view.reset);
      tester.view.devicePixelRatio = 1;
      tester.view.physicalSize = size;

      for (final theme in [AppTheme.lightTheme, AppTheme.darkTheme]) {
        await tester.pumpWidget(
          _wrapHome(
            theme: theme,
            overrides: [
              dashboardUserProvider
                  .overrideWithValue(DashboardFixtures.stitchUser()),
              continueLearningProvider.overrideWithValue(
                DashboardFixtures.stitchContinueLearning(),
              ),
              dashboardScansProvider
                  .overrideWithValue(DashboardFixtures.stitchScans()),
            ],
          ),
        );
        await tester.pumpAndSettle();
        expect(tester.takeException(), isNull);
      }
    });
  }
}
