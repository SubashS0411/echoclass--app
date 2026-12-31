import 'package:flutter/material.dart';
import 'package:material_symbols_icons/symbols.dart';

import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/app_radii.dart';
import '../../../../core/theme/app_spacing.dart';
import '../../../../core/theme/app_typography.dart';
import '../../../../core/widgets/echo_bottom_sheet.dart';
import '../../../../core/widgets/echo_button.dart';

/// Bottom sheet opened from "Not this?" allowing the student to pick an
/// alternative match (re-analyzing the same photo) or retake the photo.
Future<void> showNotThisSheet(
  BuildContext context, {
  required List<String> alternatives,
  required ValueChanged<String> onSelectAlternative,
  required VoidCallback onRetake,
}) {
  return showModalBottomSheet<void>(
    context: context,
    isScrollControlled: true,
    backgroundColor: Colors.transparent,
    builder: (context) => _NotThisSheet(
      alternatives: alternatives,
      onSelectAlternative: onSelectAlternative,
      onRetake: onRetake,
    ),
  );
}

class _NotThisSheet extends StatelessWidget {
  const _NotThisSheet({
    required this.alternatives,
    required this.onSelectAlternative,
    required this.onRetake,
  });

  final List<String> alternatives;
  final ValueChanged<String> onSelectAlternative;
  final VoidCallback onRetake;

  @override
  Widget build(BuildContext context) {
    final colors = context.echoColors;

    return EchoBottomSheet(
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Text(
            'Not the right object?',
            style: AppTypography.headlineMd(color: colors.onSurface),
          ),
          const SizedBox(height: AppSpacing.xs),
          Text(
            alternatives.isNotEmpty
                ? 'Choose a closer match to re-analyze the same photo, or retake a clearer shot.'
                : 'Try retaking the photo closer up with better lighting and one object in the frame.',
            style: AppTypography.bodyMd(color: colors.outline),
          ),
          if (alternatives.isNotEmpty) ...[
            const SizedBox(height: AppSpacing.md),
            for (final alt in alternatives) ...[
              Padding(
                padding: const EdgeInsets.only(bottom: AppSpacing.sm),
                child: Material(
                  color: colors.surfaceContainerLow,
                  borderRadius: AppRadii.radiusFull,
                  child: InkWell(
                    borderRadius: AppRadii.radiusFull,
                    onTap: () {
                      Navigator.of(context).pop();
                      onSelectAlternative(alt);
                    },
                    child: Container(
                      constraints: const BoxConstraints(
                        minHeight: AppSpacing.minTouchTarget,
                      ),
                      padding: const EdgeInsets.symmetric(
                        horizontal: AppSpacing.md,
                        vertical: AppSpacing.sm,
                      ),
                      decoration: BoxDecoration(
                        borderRadius: AppRadii.radiusFull,
                        border: Border.all(color: colors.outlineVariant),
                      ),
                      child: Row(
                        children: [
                          Icon(
                            Symbols.auto_awesome,
                            size: 18,
                            color: colors.primary,
                          ),
                          const SizedBox(width: AppSpacing.sm),
                          Expanded(
                            child: Text(
                              alt,
                              style: AppTypography.titleMd(
                                color: colors.onSurface,
                              ),
                            ),
                          ),
                          Icon(
                            Symbols.arrow_forward,
                            size: 18,
                            color: colors.outline,
                          ),
                        ],
                      ),
                    ),
                  ),
                ),
              ),
            ],
          ],
          const SizedBox(height: AppSpacing.md),
          EchoButton(
            label: 'Retake photo',
            leadingIcon: Symbols.photo_camera,
            onPressed: () {
              Navigator.of(context).pop();
              onRetake();
            },
          ),
          const SizedBox(height: AppSpacing.xs),
          TextButton(
            onPressed: () => Navigator.of(context).pop(),
            style: TextButton.styleFrom(
              minimumSize: const Size(
                AppSpacing.minTouchTarget,
                AppSpacing.minTouchTarget,
              ),
              foregroundColor: colors.outline,
            ),
            child: Text(
              'Cancel',
              style: AppTypography.labelMd(color: colors.outline),
            ),
          ),
        ],
      ),
    );
  }
}
