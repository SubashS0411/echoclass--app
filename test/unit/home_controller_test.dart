import 'package:echoclass/core/constants/app_categories.dart';
import 'package:echoclass/features/home/application/home_controller.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';

import '../fixtures/dashboard_fixtures.dart';

void main() {
  ProviderContainer createContainer() {
    final container = ProviderContainer(
      overrides: [
        dashboardScansProvider.overrideWithValue(
          DashboardFixtures.stitchScans(),
        ),
      ],
    );
    addTearDown(container.dispose);
    return container;
  }

  group('HomeFilterController', () {
    test('returns all scans when no filter is active', () {
      final container = createContainer();
      expect(container.read(filteredDashboardScansProvider), hasLength(4));
    });

    test('toggles category on and off', () {
      final container = createContainer();
      final controller = container.read(homeFilterControllerProvider.notifier);

      controller.toggleCategory(ScanCategory.machines);
      var filtered = container.read(filteredDashboardScansProvider);
      expect(filtered.map((e) => e.title), [
        'Induction Motor',
        'Centrifugal Pump',
      ]);

      // Tapping active category again clears it.
      controller.toggleCategory(ScanCategory.machines);
      filtered = container.read(filteredDashboardScansProvider);
      expect(filtered, hasLength(4));
    });

    test('filters by case-insensitive search query and category together', () {
      final container = createContainer();
      final controller = container.read(homeFilterControllerProvider.notifier);

      controller.setSearchQuery('arduino');
      expect(
        container.read(filteredDashboardScansProvider).map((e) => e.title),
        ['Arduino Uno R3'],
      );

      controller.toggleCategory(ScanCategory.machines);
      expect(container.read(filteredDashboardScansProvider), isEmpty);

      controller.clearFilters();
      expect(container.read(filteredDashboardScansProvider), hasLength(4));
    });
  });
}
