import 'package:flutter/material.dart';

import '../../../core/constants/app_categories.dart';

/// Pure presentation data model for a scan card on the Dashboard.
@immutable
class DashboardScanItem {
  const DashboardScanItem({
    required this.id,
    required this.title,
    required this.category,
    required this.relativeTimeLabel,
    this.imageProvider,
    this.localImagePath,
  });

  final String id;
  final String title;
  final ScanCategory category;
  final String relativeTimeLabel;
  final ImageProvider<Object>? imageProvider;
  final String? localImagePath;

  String get subtitle => '${category.label} · $relativeTimeLabel';
}

/// Pure presentation data model for the "Continue learning" progress-ring card.
@immutable
class ContinueLearningItem {
  const ContinueLearningItem({
    required this.scanId,
    required this.title,
    required this.subtitle,
    required this.progress,
  });

  final String scanId;
  final String title;
  final String subtitle;

  /// Normalized progress in `0.0..1.0`.
  final double progress;
}

/// User profile slice shown in the Dashboard header.
@immutable
class DashboardUser {
  const DashboardUser({
    required this.displayName,
    this.avatarProvider,
    this.localAvatarPath,
  });

  final String displayName;
  final ImageProvider<Object>? avatarProvider;
  final String? localAvatarPath;
}

/// Interactive filter/search state for the Home Dashboard.
@immutable
class HomeFilterState {
  const HomeFilterState({
    this.searchQuery = '',
    this.selectedCategory,
  });

  final String searchQuery;
  final ScanCategory? selectedCategory;

  HomeFilterState copyWith({
    String? searchQuery,
    ScanCategory? selectedCategory,
    bool clearCategory = false,
  }) {
    return HomeFilterState(
      searchQuery: searchQuery ?? this.searchQuery,
      selectedCategory:
          clearCategory ? null : (selectedCategory ?? this.selectedCategory),
    );
  }
}
