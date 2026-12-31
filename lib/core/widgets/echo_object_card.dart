import 'dart:io';

import 'package:flutter/material.dart';
import 'package:material_symbols_icons/symbols.dart';

import '../theme/app_colors.dart';
import '../theme/app_radii.dart';
import '../theme/app_shadows.dart';
import '../theme/app_spacing.dart';
import '../theme/app_typography.dart';

/// Elevated grid card matching Stitch `card-elevated` on Home Recent Scans.
class EchoObjectCard extends StatelessWidget {
  const EchoObjectCard({
    super.key,
    required this.title,
    required this.subtitle,
    this.imageProvider,
    this.localImagePath,
    required this.onTap,
  });

  final String title;
  final String subtitle;
  final ImageProvider<Object>? imageProvider;
  final String? localImagePath;
  final VoidCallback onTap;

  ImageProvider<Object>? _resolveImage() {
    if (imageProvider != null) return imageProvider;
    final path = localImagePath;
    if (path != null && path.isNotEmpty) {
      final file = File(path);
      if (file.existsSync()) return FileImage(file);
    }
    return null;
  }

  Widget _buildPlaceholder(EchoColors colors) {
    return ColoredBox(
      color: colors.surfaceContainer,
      child: Center(
        child: Icon(
          Symbols.center_focus_strong,
          size: 32,
          color: colors.primary,
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final colors = context.echoColors;
    final resolved = _resolveImage();

    return Semantics(
      button: true,
      label: '$title, $subtitle',
      child: DecoratedBox(
        decoration: BoxDecoration(
          color: colors.surface,
          borderRadius: AppRadii.radiusLg,
          border: colors.isDark
              ? Border.all(color: colors.outlineVariant, width: 1)
              : null,
          boxShadow: colors.isDark ? AppShadows.none : AppShadows.cardLight,
        ),
        child: Material(
          color: Colors.transparent,
          borderRadius: AppRadii.radiusLg,
          clipBehavior: Clip.antiAlias,
          child: InkWell(
            onTap: onTap,
            borderRadius: AppRadii.radiusLg,
            child: Padding(
              padding: const EdgeInsets.all(AppSpacing.sm),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  ClipRRect(
                    borderRadius: AppRadii.radiusMd,
                    child: SizedBox(
                      width: double.infinity,
                      height: 96,
                      child: resolved != null
                          ? Image(
                              image: resolved,
                              fit: BoxFit.cover,
                              errorBuilder: (context, error, stackTrace) =>
                                  _buildPlaceholder(colors),
                            )
                          : _buildPlaceholder(colors),
                    ),
                  ),
                  const SizedBox(height: AppSpacing.sm),
                  Padding(
                    padding: const EdgeInsets.fromLTRB(
                      AppSpacing.xs,
                      0,
                      AppSpacing.xs,
                      AppSpacing.xs,
                    ),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          title,
                          maxLines: 2,
                          overflow: TextOverflow.ellipsis,
                          style: AppTypography.titleMd(color: colors.onSurface),
                        ),
                        const SizedBox(height: AppSpacing.xs),
                        Text(
                          subtitle,
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: AppTypography.bodySm(color: colors.outline),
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
    );
  }
}
