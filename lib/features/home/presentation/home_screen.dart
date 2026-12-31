import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_symbols_icons/symbols.dart';

import '../../../core/constants/app_categories.dart';
import '../../../core/theme/app_colors.dart';
import '../../../core/theme/app_radii.dart';
import '../../../core/theme/app_shadows.dart';
import '../../../core/theme/app_spacing.dart';
import '../../../core/theme/app_typography.dart';
import '../../../core/widgets/echo_bottom_nav_dock.dart';
import '../../../core/widgets/echo_chip.dart';
import '../../../core/widgets/echo_hero_card.dart';
import '../../../core/widgets/echo_object_card.dart';
import '../../../core/widgets/echo_search_bar.dart';
import '../application/home_controller.dart';
import '../domain/dashboard_models.dart';
import 'widgets/continue_learning_card.dart';
import 'widgets/home_header.dart';

/// EchoClass Dashboard (`3. Home (Light)` & `3b. Home (Dark)` from Stitch MCP).
///
/// Renders all Stitch UI components with real Riverpod-driven search and
/// category filtering. When no real scans are loaded yet, displays a clean
/// empty state rather than hardcoded sample records.
class HomeScreen extends ConsumerStatefulWidget {
  const HomeScreen({
    super.key,
    this.greetingOverride,
    this.onScanTap,
    this.onProfileTap,
    this.onSeeAllTap,
    this.onContinueTap,
    this.onScanItemTap,
    this.onNavTabSelected,
  });

  final String? greetingOverride;
  final VoidCallback? onScanTap;
  final VoidCallback? onProfileTap;
  final VoidCallback? onSeeAllTap;
  final ValueChanged<ContinueLearningItem>? onContinueTap;
  final ValueChanged<DashboardScanItem>? onScanItemTap;
  final ValueChanged<EchoNavTab>? onNavTabSelected;

  @override
  ConsumerState<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends ConsumerState<HomeScreen> {
  final TextEditingController _searchController = TextEditingController();

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  String _timeGreeting() {
    if (widget.greetingOverride != null) return widget.greetingOverride!;
    final hour = DateTime.now().hour;
    if (hour < 12) return 'Good morning,';
    if (hour < 17) return 'Good afternoon,';
    return 'Good evening,';
  }

  void _showPendingNotice(String message) {
    final messenger = ScaffoldMessenger.maybeOf(context);
    if (messenger == null) return;
    messenger
      ..hideCurrentSnackBar()
      ..showSnackBar(
        SnackBar(
          content: Text(message),
          behavior: SnackBarBehavior.floating,
        ),
      );
  }

  void _handleScanTap() {
    if (widget.onScanTap != null) {
      widget.onScanTap!();
    } else {
      _showPendingNotice('Camera scanning is implemented in a later phase.');
    }
  }

  void _handleProfileTap() {
    if (widget.onProfileTap != null) {
      widget.onProfileTap!();
    } else {
      _showPendingNotice('Profile opens after Phase 6 setup.');
    }
  }

  void _handleSeeAllTap() {
    if (widget.onSeeAllTap != null) {
      widget.onSeeAllTap!();
    } else {
      _showPendingNotice('Notebook opens after Phase 4 setup.');
    }
  }

  void _handleNavSelected(EchoNavTab tab) {
    if (tab == EchoNavTab.home) return;
    if (widget.onNavTabSelected != null) {
      widget.onNavTabSelected!(tab);
      return;
    }
    final label = switch (tab) {
      EchoNavTab.home => 'Home',
      EchoNavTab.notebook => 'Notebook opens after Phase 4 setup.',
      EchoNavTab.quiz => 'Quiz opens after Phase 5 setup.',
      EchoNavTab.profile => 'Profile opens after Phase 6 setup.',
    };
    _showPendingNotice(label);
  }

  @override
  Widget build(BuildContext context) {
    final colors = context.echoColors;
    final user = ref.watch(dashboardUserProvider);
    final continueItem = ref.watch(continueLearningProvider);
    final allScans = ref.watch(dashboardScansProvider);
    final filteredScans = ref.watch(filteredDashboardScansProvider);
    final filter = ref.watch(homeFilterControllerProvider);
    final filterController = ref.read(homeFilterControllerProvider.notifier);

    final bottomClearance = 104 + MediaQuery.paddingOf(context).bottom;

    return Scaffold(
      backgroundColor: colors.background,
      body: Stack(
        children: [
          SafeArea(
            bottom: false,
            child: Align(
              alignment: Alignment.topCenter,
              child: ConstrainedBox(
                constraints: const BoxConstraints(maxWidth: 480),
                child: SingleChildScrollView(
                  padding: EdgeInsets.only(bottom: bottomClearance),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      HomeHeader(
                        greeting: _timeGreeting(),
                        user: user,
                        onAvatarTap: _handleProfileTap,
                      ),
                      Padding(
                        padding: AppSpacing.pageHorizontal,
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.stretch,
                          children: [
                            EchoSearchBar(
                              controller: _searchController,
                              onChanged: filterController.setSearchQuery,
                              onClear: () =>
                                  filterController.setSearchQuery(''),
                            ),
                            const SizedBox(height: AppSpacing.md),
                            _CategoryChipStrip(
                              selectedCategory: filter.selectedCategory,
                              onSelected: filterController.toggleCategory,
                            ),
                            const SizedBox(height: AppSpacing.md),
                            EchoHeroCard(
                              title: 'Scan an object',
                              subtitle:
                                  'Point at lab gear to inspect parts & theory',
                              onTap: _handleScanTap,
                            ),
                            if (continueItem != null) ...[
                              const SizedBox(height: AppSpacing.md),
                              ContinueLearningCard(
                                item: continueItem,
                                onTap: () {
                                  if (widget.onContinueTap != null) {
                                    widget.onContinueTap!(continueItem);
                                  } else {
                                    _showPendingNotice(
                                      'Scan results open in the next phase.',
                                    );
                                  }
                                },
                              ),
                            ],
                            const SizedBox(height: AppSpacing.md),
                            _RecentScansSection(
                              allScansCount: allScans.length,
                              scans: filteredScans,
                              hasActiveFilter: filter.selectedCategory != null ||
                                  filter.searchQuery.trim().isNotEmpty,
                              onSeeAllTap: _handleSeeAllTap,
                              onScanTap: _handleScanTap,
                              onClearFilters: () {
                                _searchController.clear();
                                filterController.clearFilters();
                              },
                              onItemTap: (item) {
                                if (widget.onScanItemTap != null) {
                                  widget.onScanItemTap!(item);
                                } else {
                                  _showPendingNotice(
                                    'Scan details open in the next phase.',
                                  );
                                }
                              },
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ),
          ),
          Positioned(
            left: 0,
            right: 0,
            bottom: 0,
            child: EchoBottomNavDock(
              currentTab: EchoNavTab.home,
              onTabSelected: _handleNavSelected,
              onScanPressed: _handleScanTap,
            ),
          ),
        ],
      ),
    );
  }
}

class _CategoryChipStrip extends StatelessWidget {
  const _CategoryChipStrip({
    required this.selectedCategory,
    required this.onSelected,
  });

  final ScanCategory? selectedCategory;
  final ValueChanged<ScanCategory> onSelected;

  @override
  Widget build(BuildContext context) {
    return SingleChildScrollView(
      scrollDirection: Axis.horizontal,
      clipBehavior: Clip.none,
      padding: const EdgeInsets.only(bottom: AppSpacing.xs),
      child: Row(
        children: [
          for (var i = 0; i < ScanCategory.values.length; i++) ...[
            if (i > 0) const SizedBox(width: AppSpacing.sm),
            EchoChip(
              label: ScanCategory.values[i].label,
              selected: selectedCategory == ScanCategory.values[i],
              onTap: () => onSelected(ScanCategory.values[i]),
            ),
          ],
        ],
      ),
    );
  }
}

class _RecentScansSection extends StatelessWidget {
  const _RecentScansSection({
    required this.allScansCount,
    required this.scans,
    required this.hasActiveFilter,
    required this.onSeeAllTap,
    required this.onScanTap,
    required this.onClearFilters,
    required this.onItemTap,
  });

  final int allScansCount;
  final List<DashboardScanItem> scans;
  final bool hasActiveFilter;
  final VoidCallback onSeeAllTap;
  final VoidCallback onScanTap;
  final VoidCallback onClearFilters;
  final ValueChanged<DashboardScanItem> onItemTap;

  @override
  Widget build(BuildContext context) {
    final colors = context.echoColors;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Expanded(
              child: Text(
                'Recent scans',
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: AppTypography.headlineSm(color: colors.onBackground),
              ),
            ),
            const SizedBox(width: AppSpacing.sm),
            TextButton(
              onPressed: onSeeAllTap,
              style: TextButton.styleFrom(
                foregroundColor: colors.primary,
                minimumSize: const Size(48, AppSpacing.minTouchTarget),
                padding: const EdgeInsets.symmetric(horizontal: AppSpacing.sm),
              ),
              child: Text(
                'See all',
                style: AppTypography.labelMd(color: colors.primary),
              ),
            ),
          ],
        ),
        const SizedBox(height: AppSpacing.sm),
        if (scans.isEmpty)
          _EmptyRecentScansCard(
            isFiltered: allScansCount > 0 && hasActiveFilter,
            onAction: allScansCount > 0 && hasActiveFilter
                ? onClearFilters
                : onScanTap,
          )
        else
          _EqualHeightTwoColGrid(
            items: scans,
            onItemTap: onItemTap,
          ),
      ],
    );
  }
}

class _EqualHeightTwoColGrid extends StatelessWidget {
  const _EqualHeightTwoColGrid({
    required this.items,
    required this.onItemTap,
  });

  final List<DashboardScanItem> items;
  final ValueChanged<DashboardScanItem> onItemTap;

  @override
  Widget build(BuildContext context) {
    final rows = <Widget>[];
    for (var i = 0; i < items.length; i += 2) {
      if (i > 0) rows.add(const SizedBox(height: AppSpacing.md));
      final left = items[i];
      final right = i + 1 < items.length ? items[i + 1] : null;
      rows.add(
        IntrinsicHeight(
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Expanded(
                child: EchoObjectCard(
                  title: left.title,
                  subtitle: left.subtitle,
                  imageProvider: left.imageProvider,
                  localImagePath: left.localImagePath,
                  onTap: () => onItemTap(left),
                ),
              ),
              const SizedBox(width: AppSpacing.md),
              Expanded(
                child: right != null
                    ? EchoObjectCard(
                        title: right.title,
                        subtitle: right.subtitle,
                        imageProvider: right.imageProvider,
                        localImagePath: right.localImagePath,
                        onTap: () => onItemTap(right),
                      )
                    : const SizedBox.shrink(),
              ),
            ],
          ),
        ),
      );
    }
    return Column(children: rows);
  }
}

class _EmptyRecentScansCard extends StatelessWidget {
  const _EmptyRecentScansCard({
    required this.isFiltered,
    required this.onAction,
  });

  final bool isFiltered;
  final VoidCallback onAction;

  @override
  Widget build(BuildContext context) {
    final colors = context.echoColors;

    return Container(
      padding: const EdgeInsets.all(AppSpacing.lg),
      decoration: BoxDecoration(
        color: colors.surface,
        borderRadius: AppRadii.radiusLg,
        border: colors.isDark
            ? Border.all(color: colors.outlineVariant, width: 1)
            : null,
        boxShadow: colors.isDark ? AppShadows.none : AppShadows.cardLight,
      ),
      child: Column(
        children: [
          Container(
            width: 56,
            height: 56,
            decoration: BoxDecoration(
              color: colors.surfaceContainer,
              shape: BoxShape.circle,
            ),
            child: Icon(
              isFiltered ? Symbols.search_off : Symbols.center_focus_strong,
              size: 28,
              color: colors.primary,
            ),
          ),
          const SizedBox(height: AppSpacing.md),
          Text(
            isFiltered ? 'No matching scans' : 'No scans yet',
            textAlign: TextAlign.center,
            style: AppTypography.titleLg(color: colors.onSurface),
          ),
          const SizedBox(height: AppSpacing.xs),
          Text(
            isFiltered
                ? 'Try a different keyword or clear the category filter.'
                : 'Scan a motor, circuit, or lab tool to build your history.',
            textAlign: TextAlign.center,
            style: AppTypography.bodySm(color: colors.outline),
          ),
          const SizedBox(height: AppSpacing.md),
          FilledButton(
            onPressed: onAction,
            style: FilledButton.styleFrom(
              backgroundColor: colors.primary,
              foregroundColor: colors.onPrimary,
              minimumSize: const Size(160, AppSpacing.minTouchTarget),
              shape: const StadiumBorder(),
            ),
            child: Text(
              isFiltered ? 'Clear filters' : 'Scan an object',
              style: AppTypography.labelLg(color: colors.onPrimary),
            ),
          ),
        ],
      ),
    );
  }
}
