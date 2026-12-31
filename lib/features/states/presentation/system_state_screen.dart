import 'package:flutter/material.dart';
import 'package:material_symbols_icons/symbols.dart';

import '../../../core/errors/app_exception.dart';
import '../../../core/theme/app_colors.dart';
import '../../../core/theme/app_radii.dart';
import '../../../core/theme/app_spacing.dart';
import '../../../core/theme/app_typography.dart';
import '../../../core/widgets/echo_confidence_badge.dart';
import '../../../core/widgets/echo_icon_button.dart';
import '../../../core/widgets/echo_state_card.dart';

/// Shared Light/Dark screen for system edge states matching Stitch `12. States`.
class SystemStateScreen extends StatelessWidget {
  const SystemStateScreen({
    super.key,
    required this.icon,
    required this.tone,
    required this.title,
    required this.message,
    required this.actionLabel,
    required this.onAction,
    this.badge,
    this.secondaryLabel,
    this.onSecondaryAction,
    this.alternatives = const [],
    this.onAlternativeSelected,
    this.onBack,
    this.headerTitle,
  });

  factory SystemStateScreen.fromFailure({
    Key? key,
    required AppException failure,
    required VoidCallback onPrimaryAction,
    VoidCallback? onSecondaryAction,
    ValueChanged<String>? onAlternativeSelected,
    VoidCallback? onBack,
  }) {
    final (IconData icon, EchoStateTone tone, String actionLabel,
        String? secondaryLabel, Widget? badge) = switch (failure.kind) {
      AppFailureKind.cameraDenied ||
      AppFailureKind.cameraPermanentlyDenied =>
        (
          Symbols.no_photography,
          EchoStateTone.error,
          failure.kind == AppFailureKind.cameraPermanentlyDenied
              ? 'Open settings'
              : 'Allow camera',
          'Pick from gallery',
          null,
        ),
      AppFailureKind.cameraUnavailable => (
          Symbols.videocam_off,
          EchoStateTone.error,
          'Retry',
          'Pick from gallery',
          null,
        ),
      AppFailureKind.offline => (
          Symbols.wifi_off,
          EchoStateTone.warning,
          'Retry',
          'Retake photo',
          null,
        ),
      AppFailureKind.timeout => (
          Symbols.hourglass_disabled,
          EchoStateTone.error,
          'Retry',
          'Retake photo',
          null,
        ),
      AppFailureKind.rateLimited => (
          Symbols.speed,
          EchoStateTone.warning,
          'Retry',
          'Retake photo',
          null,
        ),
      AppFailureKind.invalidResponse => (
          Symbols.error_outline,
          EchoStateTone.error,
          'Retry',
          'Retake photo',
          null,
        ),
      AppFailureKind.unrecognisedObject => (
          Symbols.search_off,
          EchoStateTone.warning,
          'Retake photo',
          null,
          const EchoConfidenceBadge(level: ConfidenceLevel.low),
        ),
      AppFailureKind.lowConfidence => (
          Symbols.center_focus_weak,
          EchoStateTone.warning,
          'Retake photo',
          null,
          const EchoConfidenceBadge(level: ConfidenceLevel.low),
        ),
      AppFailureKind.serviceNotEnabled || AppFailureKind.appCheckFailed => (
          Symbols.gpp_maybe,
          EchoStateTone.error,
          'Retry',
          'Retake photo',
          null,
        ),
      _ => (
          Symbols.error_outline,
          EchoStateTone.error,
          'Retry',
          'Retake photo',
          null,
        ),
    };

    return SystemStateScreen(
      key: key,
      icon: icon,
      tone: tone,
      title: failure.title,
      message: failure.message,
      actionLabel: actionLabel,
      onAction: onPrimaryAction,
      badge: badge,
      secondaryLabel: onSecondaryAction != null ? secondaryLabel : null,
      onSecondaryAction: onSecondaryAction,
      alternatives: failure.alternatives,
      onAlternativeSelected: onAlternativeSelected,
      onBack: onBack,
    );
  }

  final IconData icon;
  final EchoStateTone tone;
  final String title;
  final String message;
  final String actionLabel;
  final VoidCallback onAction;
  final Widget? badge;
  final String? secondaryLabel;
  final VoidCallback? onSecondaryAction;
  final List<String> alternatives;
  final ValueChanged<String>? onAlternativeSelected;
  final VoidCallback? onBack;
  final String? headerTitle;

  @override
  Widget build(BuildContext context) {
    final colors = context.echoColors;

    return Scaffold(
      backgroundColor: colors.background,
      body: SafeArea(
        child: Padding(
          padding: const EdgeInsets.symmetric(
            horizontal: AppSpacing.md,
            vertical: AppSpacing.md,
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              if (onBack != null || headerTitle != null)
                Padding(
                  padding: const EdgeInsets.only(bottom: AppSpacing.md),
                  child: Row(
                    children: [
                      if (onBack != null)
                        EchoIconButton(
                          icon: Symbols.arrow_back,
                          semanticLabel: 'Back',
                          variant: EchoIconButtonVariant.surface,
                          onPressed: onBack,
                        ),
                      if (onBack != null && headerTitle != null)
                        const SizedBox(width: AppSpacing.sm),
                      if (headerTitle != null)
                        Expanded(
                          child: Text(
                            headerTitle!,
                            style: AppTypography.headlineMd(
                              color: colors.onBackground,
                            ),
                          ),
                        ),
                    ],
                  ),
                ),
              Expanded(
                child: Center(
                  child: SingleChildScrollView(
                    child: ConstrainedBox(
                      constraints: const BoxConstraints(maxWidth: 420),
                      child: Column(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          EchoStateCard(
                            icon: icon,
                            tone: tone,
                            badge: badge,
                            title: title,
                            message: message,
                            actionLabel: actionLabel,
                            onRetry: onAction,
                            secondaryLabel: secondaryLabel,
                            onSecondaryPressed: onSecondaryAction,
                          ),
                          if (alternatives.isNotEmpty &&
                              onAlternativeSelected != null) ...[
                            const SizedBox(height: AppSpacing.md),
                            Text(
                              'Did you mean one of these?',
                              style: AppTypography.labelMd(
                                color: colors.outline,
                              ),
                            ),
                            const SizedBox(height: AppSpacing.sm),
                            Wrap(
                              spacing: AppSpacing.sm,
                              runSpacing: AppSpacing.sm,
                              alignment: WrapAlignment.center,
                              children: [
                                for (final alt in alternatives)
                                  ActionChip(
                                    label: Text(
                                      alt,
                                      style: AppTypography.labelMd(
                                        color: colors.onSurfaceContainer,
                                      ),
                                    ),
                                    backgroundColor: colors.surfaceContainer,
                                    side: BorderSide.none,
                                    shape: const RoundedRectangleBorder(
                                      borderRadius: AppRadii.radiusFull,
                                    ),
                                    onPressed: () =>
                                        onAlternativeSelected!(alt),
                                  ),
                              ],
                            ),
                          ],
                        ],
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
