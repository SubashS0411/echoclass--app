import 'package:flutter/material.dart';
import 'package:material_symbols_icons/symbols.dart';

import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/app_spacing.dart';
import '../../../../core/theme/app_typography.dart';
import '../../../../core/widgets/echo_bottom_sheet.dart';
import '../../../../core/widgets/echo_button.dart';

/// First-scan disclosure explaining that photos are sent to Google Gemini.
Future<bool> showAiPhotoConsentSheet(BuildContext context) async {
  final accepted = await showModalBottomSheet<bool>(
    context: context,
    isScrollControlled: true,
    backgroundColor: Colors.transparent,
    builder: (context) => const _AiPhotoConsentSheet(),
  );
  return accepted ?? false;
}

class _AiPhotoConsentSheet extends StatelessWidget {
  const _AiPhotoConsentSheet();

  @override
  Widget build(BuildContext context) {
    final colors = context.echoColors;

    return EchoBottomSheet(
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Row(
            children: [
              Container(
                width: 48,
                height: 48,
                decoration: BoxDecoration(
                  color: colors.surfaceContainer,
                  shape: BoxShape.circle,
                ),
                child: Icon(
                  Symbols.privacy_tip,
                  size: 24,
                  color: colors.primary,
                ),
              ),
              const SizedBox(width: AppSpacing.md),
              Expanded(
                child: Text(
                  'Before your first scan',
                  style: AppTypography.headlineMd(color: colors.onSurface),
                ),
              ),
            ],
          ),
          const SizedBox(height: AppSpacing.md),
          Text(
            'Photos you scan are sent to Google (Gemini AI) for analysis and '
            'may be used by Google to improve its products.',
            style: AppTypography.bodyMd(color: colors.onSurface),
          ),
          const SizedBox(height: AppSpacing.sm),
          Text(
            'Avoid scanning faces, people, or sensitive personal documents.',
            style: AppTypography.bodySm(color: colors.outline),
          ),
          const SizedBox(height: AppSpacing.lg),
          EchoButton(
            label: 'Agree & continue',
            onPressed: () => Navigator.of(context).pop(true),
          ),
          const SizedBox(height: AppSpacing.xs),
          TextButton(
            onPressed: () => Navigator.of(context).pop(false),
            style: TextButton.styleFrom(
              minimumSize: const Size(
                AppSpacing.minTouchTarget,
                AppSpacing.minTouchTarget,
              ),
              foregroundColor: colors.outline,
            ),
            child: Text(
              'Not now',
              style: AppTypography.labelMd(color: colors.outline),
            ),
          ),
        ],
      ),
    );
  }
}
