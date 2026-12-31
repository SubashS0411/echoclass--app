import 'package:flutter/material.dart';
import 'package:material_symbols_icons/symbols.dart';

import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/app_spacing.dart';
import '../../../../core/theme/app_typography.dart';
import '../../../../core/widgets/echo_bottom_sheet.dart';
import '../../../../core/widgets/echo_button.dart';

Future<void> showCameraTipsSheet(BuildContext context) {
  return showModalBottomSheet<void>(
    context: context,
    isScrollControlled: true,
    backgroundColor: Colors.transparent,
    builder: (context) => const _CameraTipsSheet(),
  );
}

class _CameraTipsSheet extends StatelessWidget {
  const _CameraTipsSheet();

  @override
  Widget build(BuildContext context) {
    final colors = context.echoColors;

    const tips = [
      (Symbols.center_focus_strong, 'Center one object inside the cyan brackets.'),
      (Symbols.wb_sunny, 'Use bright, even lighting and avoid strong glare.'),
      (Symbols.straighten, 'Hold steady and keep the photo in sharp focus.'),
      (Symbols.photo_library, 'You can also pick a clear photo from your gallery.'),
    ];

    return EchoBottomSheet(
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Text(
            'Tips for better scans',
            style: AppTypography.headlineMd(color: colors.onSurface),
          ),
          const SizedBox(height: AppSpacing.md),
          for (final (icon, text) in tips) ...[
            Padding(
              padding: const EdgeInsets.only(bottom: AppSpacing.sm),
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Icon(icon, size: 20, color: colors.primary),
                  const SizedBox(width: AppSpacing.sm),
                  Expanded(
                    child: Text(
                      text,
                      style: AppTypography.bodyMd(color: colors.onSurface),
                    ),
                  ),
                ],
              ),
            ),
          ],
          const SizedBox(height: AppSpacing.md),
          EchoButton(
            label: 'Got it',
            onPressed: () => Navigator.of(context).pop(),
          ),
        ],
      ),
    );
  }
}
