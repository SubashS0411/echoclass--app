import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:material_symbols_icons/symbols.dart';

import '../theme/app_colors.dart';
import '../theme/app_radii.dart';
import '../theme/app_shadows.dart';
import '../theme/app_spacing.dart';
import '../theme/app_typography.dart';

enum EchoNavTab { home, notebook, quiz, profile }

/// Floating pill bottom navigation dock matching Stitch Home (Light & Dark).
///
/// Adapts fluidly on narrower Android devices (`min(width - 32, 358)`) and
/// respects Android gesture-bar safe-area insets.
class EchoBottomNavDock extends StatelessWidget {
  const EchoBottomNavDock({
    super.key,
    required this.currentTab,
    required this.onTabSelected,
    required this.onScanPressed,
  });

  final EchoNavTab currentTab;
  final ValueChanged<EchoNavTab> onTabSelected;
  final VoidCallback onScanPressed;

  static const double _fabSize = 56;
  static const double _fabRise = 20;
  static const double _dockHeight = 60;

  @override
  Widget build(BuildContext context) {
    final colors = context.echoColors;
    final media = MediaQuery.of(context);
    final dockWidth = math.min(
      media.size.width - (AppSpacing.md * 2),
      AppSpacing.maxDockWidth,
    );
    final horizontalPadding =
        dockWidth < 330 ? AppSpacing.sm : AppSpacing.md;

    final dockBg = colors.isDark ? colors.surface : colors.secondary;
    final activeColor = colors.isDark ? colors.primary : colors.onSecondary;
    final inactiveColor = colors.isDark
        ? colors.outline
        : colors.onSecondary.withValues(alpha: 0.65);

    return SafeArea(
      top: false,
      minimum: const EdgeInsets.only(bottom: AppSpacing.md),
      child: Center(
        heightFactor: 1,
        child: SizedBox(
          width: dockWidth,
          height: _dockHeight + _fabRise,
          child: Stack(
            clipBehavior: Clip.none,
            alignment: Alignment.bottomCenter,
            children: [
              // Pill bar container
              Container(
                width: dockWidth,
                height: _dockHeight,
                padding: EdgeInsets.symmetric(
                  horizontal: horizontalPadding,
                  vertical: AppSpacing.xs,
                ),
                decoration: BoxDecoration(
                  color: dockBg,
                  borderRadius: AppRadii.radiusFull,
                  border: colors.isDark
                      ? Border.all(color: colors.outlineVariant, width: 1)
                      : null,
                  boxShadow:
                      colors.isDark ? AppShadows.dockDark : AppShadows.dockLight,
                ),
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Expanded(
                      child: _NavTabButton(
                        icon: Symbols.home,
                        label: 'Home',
                        selected: currentTab == EchoNavTab.home,
                        activeColor: activeColor,
                        inactiveColor: inactiveColor,
                        onTap: () => onTabSelected(EchoNavTab.home),
                      ),
                    ),
                    Expanded(
                      child: _NavTabButton(
                        icon: Symbols.book_2,
                        label: 'Notebook',
                        selected: currentTab == EchoNavTab.notebook,
                        activeColor: activeColor,
                        inactiveColor: inactiveColor,
                        onTap: () => onTabSelected(EchoNavTab.notebook),
                      ),
                    ),
                    const SizedBox(width: _fabSize + 4),
                    Expanded(
                      child: _NavTabButton(
                        icon: Symbols.quiz,
                        label: 'Quiz',
                        selected: currentTab == EchoNavTab.quiz,
                        activeColor: activeColor,
                        inactiveColor: inactiveColor,
                        onTap: () => onTabSelected(EchoNavTab.quiz),
                      ),
                    ),
                    Expanded(
                      child: _NavTabButton(
                        icon: Symbols.person,
                        label: 'Profile',
                        selected: currentTab == EchoNavTab.profile,
                        activeColor: activeColor,
                        inactiveColor: inactiveColor,
                        onTap: () => onTabSelected(EchoNavTab.profile),
                      ),
                    ),
                  ],
                ),
              ),
              // Elevated center Camera FAB (placed cleanly inside Stack for full hit area)
              Positioned(
                top: 0,
                child: Semantics(
                  button: true,
                  label: 'Scan object',
                  child: Container(
                    width: _fabSize,
                    height: _fabSize,
                    decoration: BoxDecoration(
                      shape: BoxShape.circle,
                      border: Border.all(color: colors.background, width: 4),
                      gradient: LinearGradient(
                        begin: Alignment.topLeft,
                        end: Alignment.bottomRight,
                        colors: [colors.gradientStart, colors.gradientEnd],
                      ),
                      boxShadow: colors.isDark
                          ? AppShadows.none
                          : AppShadows.cameraFabLight,
                    ),
                    child: Material(
                      color: Colors.transparent,
                      shape: const CircleBorder(),
                      clipBehavior: Clip.antiAlias,
                      child: InkWell(
                        onTap: onScanPressed,
                        customBorder: const CircleBorder(),
                        child: const Center(
                          child: Icon(
                            Symbols.photo_camera,
                            size: 26,
                            color: AppColors.lightOnPrimary,
                          ),
                        ),
                      ),
                    ),
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _NavTabButton extends StatelessWidget {
  const _NavTabButton({
    required this.icon,
    required this.label,
    required this.selected,
    required this.activeColor,
    required this.inactiveColor,
    required this.onTap,
  });

  final IconData icon;
  final String label;
  final bool selected;
  final Color activeColor;
  final Color inactiveColor;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final color = selected ? activeColor : inactiveColor;

    return Semantics(
      button: true,
      selected: selected,
      label: label,
      child: Material(
        color: Colors.transparent,
        borderRadius: AppRadii.radiusFull,
        child: InkWell(
          onTap: onTap,
          borderRadius: AppRadii.radiusFull,
          child: ConstrainedBox(
            constraints: const BoxConstraints(
              minWidth: AppSpacing.minTouchTarget,
              minHeight: AppSpacing.minTouchTarget,
            ),
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Icon(
                  icon,
                  size: 22,
                  fill: selected ? 1 : 0,
                  color: color,
                ),
                const SizedBox(height: 2),
                FittedBox(
                  fit: BoxFit.scaleDown,
                  child: Text(
                    label,
                    maxLines: 1,
                    softWrap: false,
                    style: AppTypography.labelSm(color: color),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
