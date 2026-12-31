import 'package:flutter/material.dart';

import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/app_spacing.dart';
import '../../../../core/theme/app_typography.dart';
import '../../../../core/widgets/echo_avatar.dart';
import '../../domain/dashboard_models.dart';

/// Top Dashboard header matching Stitch Home (`greeting`, `headline-lg`, `48px` avatar).
class HomeHeader extends StatelessWidget {
  const HomeHeader({
    super.key,
    required this.greeting,
    this.user,
    required this.onAvatarTap,
  });

  final String greeting;
  final DashboardUser? user;
  final VoidCallback onAvatarTap;

  @override
  Widget build(BuildContext context) {
    final colors = context.echoColors;
    final name = (user?.displayName.trim().isNotEmpty ?? false)
        ? user!.displayName.trim()
        : 'Welcome';

    return Padding(
      padding: const EdgeInsets.fromLTRB(
        AppSpacing.md,
        AppSpacing.lg,
        AppSpacing.md,
        AppSpacing.sm,
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.center,
        children: [
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  greeting,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: AppTypography.bodySm(color: colors.outline),
                ),
                Text(
                  name,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: AppTypography.headlineLg(color: colors.onBackground),
                ),
              ],
            ),
          ),
          const SizedBox(width: AppSpacing.md),
          EchoAvatar(
            size: 48,
            imageProvider: user?.avatarProvider,
            localImagePath: user?.localAvatarPath,
            displayName: user?.displayName,
            onTap: onAvatarTap,
          ),
        ],
      ),
    );
  }
}
