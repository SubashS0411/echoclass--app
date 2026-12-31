import 'package:flutter/material.dart';

import '../theme/app_colors.dart';
import '../theme/app_radii.dart';
import '../theme/app_shadows.dart';
import '../theme/app_spacing.dart';

/// Rounded-top bottom sheet surface matching Stitch `rounded-t-xl` (`28px`).
class EchoBottomSheet extends StatelessWidget {
  const EchoBottomSheet({
    super.key,
    required this.child,
    this.showDragHandle = true,
    this.padding = const EdgeInsets.fromLTRB(
      AppSpacing.md,
      AppSpacing.sm,
      AppSpacing.md,
      AppSpacing.lg,
    ),
  });

  final Widget child;
  final bool showDragHandle;
  final EdgeInsetsGeometry padding;

  @override
  Widget build(BuildContext context) {
    final colors = context.echoColors;

    return DecoratedBox(
      decoration: BoxDecoration(
        color: colors.surface,
        borderRadius: const BorderRadius.vertical(
          top: Radius.circular(AppRadii.xl),
        ),
        border: colors.isDark
            ? Border(top: BorderSide(color: colors.outlineVariant, width: 1))
            : null,
        boxShadow:
            colors.isDark ? AppShadows.none : AppShadows.bottomSheetLight,
      ),
      child: SafeArea(
        top: false,
        child: Padding(
          padding: padding,
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              if (showDragHandle) ...[
                Center(
                  child: Container(
                    width: 40,
                    height: 4,
                    margin: const EdgeInsets.symmetric(vertical: AppSpacing.xs),
                    decoration: BoxDecoration(
                      color: colors.outlineVariant,
                      borderRadius: AppRadii.radiusFull,
                    ),
                  ),
                ),
                const SizedBox(height: AppSpacing.sm),
              ],
              child,
            ],
          ),
        ),
      ),
    );
  }
}
