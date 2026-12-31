import 'package:flutter/material.dart';
import 'package:material_symbols_icons/symbols.dart';

import '../theme/app_colors.dart';
import '../theme/app_radii.dart';
import '../theme/app_shadows.dart';
import '../theme/app_spacing.dart';
import '../theme/app_theme.dart';
import '../theme/app_typography.dart';
import 'echo_button.dart';

/// Error fallback shown when Firebase, App Check, or local bootstrap fails.
class BootstrapErrorApp extends StatelessWidget {
  const BootstrapErrorApp({
    super.key,
    required this.message,
    required this.onRetry,
    this.details,
  });

  final String message;
  final String? details;
  final VoidCallback onRetry;

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'EchoClass',
      debugShowCheckedModeBanner: false,
      theme: AppTheme.lightTheme,
      home: _BootstrapErrorBody(
        message: message,
        details: details,
        onRetry: onRetry,
      ),
    );
  }
}

class _BootstrapErrorBody extends StatelessWidget {
  const _BootstrapErrorBody({
    required this.message,
    required this.onRetry,
    this.details,
  });

  final String message;
  final String? details;
  final VoidCallback onRetry;

  @override
  Widget build(BuildContext context) {
    final colors = context.echoColors;

    return Scaffold(
      body: SafeArea(
        child: Center(
          child: SingleChildScrollView(
            padding: const EdgeInsets.all(AppSpacing.md),
            child: ConstrainedBox(
              constraints: const BoxConstraints(
                maxWidth: AppSpacing.maxPhoneWidth,
              ),
              child: DecoratedBox(
                decoration: BoxDecoration(
                  color: colors.surface,
                  borderRadius: AppRadii.radiusLg,
                  boxShadow: AppShadows.cardLight,
                ),
                child: Padding(
                  padding: const EdgeInsets.all(AppSpacing.xl),
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Container(
                        width: 64,
                        height: 64,
                        decoration: BoxDecoration(
                          color: colors.error.withValues(alpha: 0.1),
                          shape: BoxShape.circle,
                        ),
                        child: Icon(
                          Symbols.error,
                          size: 32,
                          color: colors.error,
                        ),
                      ),
                      const SizedBox(height: AppSpacing.md),
                      Text(
                        "Couldn't start EchoClass",
                        textAlign: TextAlign.center,
                        style: AppTypography.headlineMd(color: colors.onSurface),
                      ),
                      const SizedBox(height: AppSpacing.sm),
                      Text(
                        message,
                        textAlign: TextAlign.center,
                        style: AppTypography.bodyMd(color: colors.outline),
                      ),
                      if (details != null && details!.isNotEmpty) ...[
                        const SizedBox(height: AppSpacing.md),
                        Container(
                          width: double.infinity,
                          padding: const EdgeInsets.all(AppSpacing.sm + 4),
                          decoration: BoxDecoration(
                            color: colors.background,
                            borderRadius: AppRadii.radiusMd,
                          ),
                          child: SelectableText(
                            details!,
                            style: AppTypography.bodySm(color: colors.onSurface),
                          ),
                        ),
                      ],
                      const SizedBox(height: AppSpacing.lg),
                      EchoButton(
                        label: 'Retry',
                        onPressed: onRetry,
                      ),
                    ],
                  ),
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}
