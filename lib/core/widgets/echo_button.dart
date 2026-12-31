import 'package:flutter/material.dart';

import '../theme/app_colors.dart';
import '../theme/app_motion.dart';
import '../theme/app_radii.dart';
import '../theme/app_shadows.dart';
import '../theme/app_spacing.dart';
import '../theme/app_typography.dart';

enum EchoButtonVariant { primary, secondary }

/// Pill CTA button matching Stitch `button-primary` and `button-secondary-dark`.
class EchoButton extends StatelessWidget {
  const EchoButton({
    super.key,
    required this.label,
    required this.onPressed,
    this.variant = EchoButtonVariant.primary,
    this.leadingIcon,
    this.trailingIcon,
    this.isLoading = false,
    this.fullWidth = true,
  });

  final String label;
  final VoidCallback? onPressed;
  final EchoButtonVariant variant;
  final IconData? leadingIcon;
  final IconData? trailingIcon;
  final bool isLoading;
  final bool fullWidth;

  @override
  Widget build(BuildContext context) {
    final colors = context.echoColors;
    final isPrimary = variant == EchoButtonVariant.primary;
    final enabled = onPressed != null && !isLoading;

    final bgColor = isPrimary ? colors.primary : colors.secondary;
    final fgColor = isPrimary ? colors.onPrimary : colors.onSecondary;
    final shadows = (colors.isDark || !enabled)
        ? AppShadows.none
        : (isPrimary
            ? AppShadows.buttonPrimaryLight
            : AppShadows.buttonSecondaryLight);

    final content = Row(
      mainAxisSize: fullWidth ? MainAxisSize.max : MainAxisSize.min,
      mainAxisAlignment: MainAxisAlignment.center,
      children: [
        if (isLoading)
          SizedBox(
            width: 18,
            height: 18,
            child: CircularProgressIndicator(
              strokeWidth: 2,
              valueColor: AlwaysStoppedAnimation<Color>(fgColor),
            ),
          )
        else ...[
          if (leadingIcon != null) ...[
            Icon(leadingIcon, size: 20, color: fgColor),
            const SizedBox(width: AppSpacing.sm),
          ],
          Flexible(
            child: Text(
              label,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: AppTypography.labelLg(color: fgColor),
            ),
          ),
          if (trailingIcon != null) ...[
            const SizedBox(width: AppSpacing.sm),
            Icon(trailingIcon, size: 20, color: fgColor),
          ],
        ],
      ],
    );

    final button = Semantics(
      button: true,
      enabled: enabled,
      label: isLoading ? '$label, loading' : label,
      excludeSemantics: true,
      child: AnimatedOpacity(
        opacity: enabled ? 1.0 : 0.4,
        duration: AppMotion.stateChange,
        curve: AppMotion.stateChangeCurve,
        child: DecoratedBox(
          decoration: BoxDecoration(
            color: bgColor,
            borderRadius: AppRadii.radiusFull,
            boxShadow: shadows,
          ),
          child: Material(
            color: Colors.transparent,
            borderRadius: AppRadii.radiusFull,
            clipBehavior: Clip.antiAlias,
            child: InkWell(
              onTap: enabled ? onPressed : null,
              borderRadius: AppRadii.radiusFull,
              child: ConstrainedBox(
                constraints: const BoxConstraints(
                  minWidth: AppSpacing.minTouchTarget,
                  minHeight: AppSpacing.minTouchTarget,
                ),
                child: Padding(
                  padding: const EdgeInsets.symmetric(
                    horizontal: AppSpacing.lg,
                    vertical: AppSpacing.sm,
                  ),
                  child: Center(
                    widthFactor: fullWidth ? null : 1,
                    child: content,
                  ),
                ),
              ),
            ),
          ),
        ),
      ),
    );

    return fullWidth ? SizedBox(width: double.infinity, child: button) : button;
  }
}
