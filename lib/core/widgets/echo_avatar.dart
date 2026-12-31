import 'dart:io';

import 'package:flutter/material.dart';
import 'package:material_symbols_icons/symbols.dart';

import '../theme/app_colors.dart';
import '../theme/app_shadows.dart';
import '../theme/app_spacing.dart';

/// Circular user avatar matching Stitch Header (`48px`) and Profile (`80px`) styling.
class EchoAvatar extends StatelessWidget {
  const EchoAvatar({
    super.key,
    this.size = 48,
    this.imageProvider,
    this.localImagePath,
    this.displayName,
    this.semanticLabel = 'Open profile',
    this.onTap,
  });

  final double size;
  final ImageProvider<Object>? imageProvider;
  final String? localImagePath;
  final String? displayName;
  final String semanticLabel;
  final VoidCallback? onTap;

  ImageProvider<Object>? _resolveImage() {
    if (imageProvider != null) return imageProvider;
    final path = localImagePath;
    if (path != null && path.isNotEmpty) {
      final file = File(path);
      if (file.existsSync()) return FileImage(file);
    }
    return null;
  }

  Widget _buildFallback(EchoColors colors) {
    final trimmed = displayName?.trim() ?? '';
    if (trimmed.isNotEmpty) {
      return ColoredBox(
        color: colors.surfaceContainer,
        child: Center(
          child: Text(
            trimmed.substring(0, 1).toUpperCase(),
            style: TextStyle(
              fontSize: size * 0.4,
              fontWeight: FontWeight.w700,
              color: colors.primary,
            ),
          ),
        ),
      );
    }
    return ColoredBox(
      color: colors.surfaceContainer,
      child: Center(
        child: Icon(
          Symbols.person,
          size: size * 0.5,
          color: colors.primary,
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final colors = context.echoColors;
    final resolved = _resolveImage();
    final visualSize = size < AppSpacing.minTouchTarget
        ? AppSpacing.minTouchTarget
        : size;

    final avatar = Container(
      width: visualSize,
      height: visualSize,
      decoration: BoxDecoration(
        shape: BoxShape.circle,
        border: Border.all(
          color: colors.isDark ? colors.outlineVariant : colors.surface,
          width: 2,
        ),
        boxShadow: colors.isDark ? AppShadows.none : AppShadows.avatarLight,
      ),
      child: ClipOval(
        child: resolved != null
            ? Image(
                image: resolved,
                fit: BoxFit.cover,
                errorBuilder: (context, error, stackTrace) =>
                    _buildFallback(colors),
              )
            : _buildFallback(colors),
      ),
    );

    if (onTap == null) return avatar;

    return Semantics(
      button: true,
      label: semanticLabel,
      child: Material(
        color: Colors.transparent,
        shape: const CircleBorder(),
        clipBehavior: Clip.antiAlias,
        child: InkWell(
          onTap: onTap,
          customBorder: const CircleBorder(),
          child: avatar,
        ),
      ),
    );
  }
}
