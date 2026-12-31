import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/constants/app_categories.dart';
import '../domain/dashboard_models.dart';

/// Current signed-in user for the Dashboard header (null until Phase 4 Auth).
final dashboardUserProvider = Provider<DashboardUser?>((ref) => null);

/// Latest "Continue learning" item (null until Phase 4 Firestore persistence).
final continueLearningProvider = Provider<ContinueLearningItem?>((ref) => null);

/// All real scans available to display on the Dashboard (empty until Phase 4).
final dashboardScansProvider =
    Provider<List<DashboardScanItem>>((ref) => const []);

/// Manages search query and category filter chip selection on the Dashboard.
class HomeFilterController extends Notifier<HomeFilterState> {
  @override
  HomeFilterState build() => const HomeFilterState();

  void setSearchQuery(String query) {
    state = state.copyWith(searchQuery: query);
  }

  void toggleCategory(ScanCategory category) {
    if (state.selectedCategory == category) {
      state = state.copyWith(clearCategory: true);
    } else {
      state = state.copyWith(selectedCategory: category);
    }
  }

  void clearFilters() {
    state = const HomeFilterState();
  }
}

final homeFilterControllerProvider =
    NotifierProvider<HomeFilterController, HomeFilterState>(
  HomeFilterController.new,
);

/// Filtered list of recent scans driven by [homeFilterControllerProvider].
final filteredDashboardScansProvider =
    Provider<List<DashboardScanItem>>((ref) {
  final scans = ref.watch(dashboardScansProvider);
  final filter = ref.watch(homeFilterControllerProvider);
  final query = filter.searchQuery.trim().toLowerCase();

  return scans.where((scan) {
    final matchesCategory = filter.selectedCategory == null ||
        scan.category == filter.selectedCategory;
    final matchesQuery = query.isEmpty ||
        scan.title.toLowerCase().contains(query) ||
        scan.category.label.toLowerCase().contains(query);
    return matchesCategory && matchesQuery;
  }).toList(growable: false);
});
