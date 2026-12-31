import 'dart:io';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_symbols_icons/symbols.dart';

import '../../../core/router/app_routes.dart';
import '../../../core/theme/app_colors.dart';
import '../../../core/theme/app_radii.dart';
import '../../../core/theme/app_shadows.dart';
import '../../../core/theme/app_spacing.dart';
import '../../../core/theme/app_typography.dart';
import '../../../core/widgets/echo_analysis_step_row.dart';
import '../../../core/widgets/echo_progress_bar.dart';
import '../../../core/widgets/echo_scan_brackets.dart';
import '../../result/application/result_controller.dart';
import '../../states/presentation/system_state_screen.dart';
import '../application/analysis_controller.dart';

/// Analyzing progress screen matching Stitch `5. Analyzing` (Light & Dark).
///
/// Automatically transitions to Result when Gemini responds, or renders
/// actionable recovery states (offline, timeout, rate limit, invalid JSON,
/// unrecognised object, or low confidence) keeping the saved local photo.
class AnalyzingScreen extends ConsumerWidget {
  const AnalyzingScreen({super.key});

  void _cancelAndReturn(BuildContext context, WidgetRef ref) {
    ref.read(analysisControllerProvider.notifier).cancel();
    if (context.canPop()) {
      context.pop();
    } else {
      context.go(AppRoutes.camera);
    }
  }

  void _retake(BuildContext context, WidgetRef ref) {
    ref.read(analysisControllerProvider.notifier).resetToIdle();
    if (context.canPop()) {
      context.pop();
    } else {
      context.go(AppRoutes.camera);
    }
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    ref.listen<AnalysisState>(analysisControllerProvider, (prev, next) {
      if (prev?.status != AnalysisStatus.succeeded &&
          next.status == AnalysisStatus.succeeded &&
          next.result != null) {
        ref.read(resultControllerProvider.notifier).reset();
        context.pushReplacement(AppRoutes.result);
      }
    });

    final state = ref.watch(analysisControllerProvider);

    if ((state.status == AnalysisStatus.error ||
            state.status == AnalysisStatus.unrecognised ||
            state.status == AnalysisStatus.lowConfidence) &&
        state.failure != null) {
      final failure = state.failure!;
      return PopScope(
        canPop: true,
        child: SystemStateScreen.fromFailure(
          failure: failure,
          onPrimaryAction: failure.canRetrySamePhoto
              ? () => ref
                  .read(analysisControllerProvider.notifier)
                  .retrySamePhoto()
              : () => _retake(context, ref),
          onSecondaryAction:
              failure.canRetrySamePhoto ? () => _retake(context, ref) : null,
          onAlternativeSelected: (alt) => ref
              .read(analysisControllerProvider.notifier)
              .retrySamePhoto(hintName: alt),
          onBack: () => _retake(context, ref),
        ),
      );
    }

    final colors = context.echoColors;
    final photoPath = state.localPhotoPath;

    final step1Status = state.step == AnalysisStep.identifying
        ? EchoStepStatus.active
        : EchoStepStatus.completed;
    final step2Status = switch (state.step) {
      AnalysisStep.identifying => EchoStepStatus.pending,
      AnalysisStep.findingParts => EchoStepStatus.active,
      AnalysisStep.writingExplanation => EchoStepStatus.completed,
    };
    final step3Status = state.step == AnalysisStep.writingExplanation
        ? EchoStepStatus.active
        : EchoStepStatus.pending;

    return PopScope(
      canPop: false,
      onPopInvokedWithResult: (didPop, _) {
        if (!didPop) {
          _cancelAndReturn(context, ref);
        }
      },
      child: Scaffold(
        backgroundColor: colors.background,
        body: SafeArea(
          child: Center(
            child: ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: 420),
              child: Padding(
                padding: const EdgeInsets.symmetric(
                  horizontal: AppSpacing.md,
                  vertical: AppSpacing.xl,
                ),
                child: Column(
                  children: [
                    Expanded(
                      child: SingleChildScrollView(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.stretch,
                          children: [
                            _CapturedPhotoCard(photoPath: photoPath),
                            const SizedBox(height: AppSpacing.lg),
                            Container(
                              padding: const EdgeInsets.all(AppSpacing.lg),
                              decoration: BoxDecoration(
                                color: colors.surface,
                                borderRadius: AppRadii.radiusLg,
                                border: colors.isDark
                                    ? Border.all(
                                        color: colors.outlineVariant,
                                        width: 1,
                                      )
                                    : null,
                                boxShadow: colors.isDark
                                    ? AppShadows.none
                                    : AppShadows.cardLight,
                              ),
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.stretch,
                                children: [
                                  Row(
                                    children: [
                                      Expanded(
                                        child: Text(
                                          'Analyzing object',
                                          style: AppTypography.headlineMd(
                                            color: colors.onSurface,
                                          ),
                                        ),
                                      ),
                                      Text(
                                        'Step ${state.stepNumber} of 3',
                                        style: AppTypography.labelSm(
                                          color: colors.primary,
                                        ).copyWith(
                                          fontFeatures:
                                              AppTypography.tabularFeatures,
                                        ),
                                      ),
                                    ],
                                  ),
                                  const SizedBox(height: AppSpacing.md),
                                  EchoProgressBar(progress: state.progress),
                                  const SizedBox(height: AppSpacing.md),
                                  EchoAnalysisStepRow(
                                    title: 'Identifying',
                                    subtitle:
                                        'Inspecting shape, labels, and details',
                                    icon: Symbols.auto_awesome,
                                    status: step1Status,
                                  ),
                                  const SizedBox(height: AppSpacing.md),
                                  EchoAnalysisStepRow(
                                    title: 'Finding parts',
                                    subtitle:
                                        'Mapping key components and structure',
                                    icon: Symbols.hub,
                                    status: step2Status,
                                  ),
                                  const SizedBox(height: AppSpacing.md),
                                  EchoAnalysisStepRow(
                                    title: 'Writing explanation',
                                    subtitle:
                                        'Preparing Beginner & Advanced notes',
                                    icon: Symbols.menu_book,
                                    status: step3Status,
                                  ),
                                ],
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),
                    const SizedBox(height: AppSpacing.md),
                    SizedBox(
                      width: double.infinity,
                      child: OutlinedButton(
                        onPressed: () => _cancelAndReturn(context, ref),
                        style: OutlinedButton.styleFrom(
                          backgroundColor: colors.surface,
                          foregroundColor: colors.onSurface,
                          side: BorderSide(color: colors.outlineVariant),
                          shape: const RoundedRectangleBorder(
                            borderRadius: AppRadii.radiusFull,
                          ),
                          minimumSize: const Size(
                            double.infinity,
                            AppSpacing.minTouchTarget,
                          ),
                        ),
                        child: Text(
                          'Cancel',
                          style: AppTypography.labelLg(color: colors.onSurface),
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}

class _CapturedPhotoCard extends StatelessWidget {
  const _CapturedPhotoCard({required this.photoPath});

  final String? photoPath;

  @override
  Widget build(BuildContext context) {
    final colors = context.echoColors;
    final path = photoPath;

    return Container(
      decoration: BoxDecoration(
        borderRadius: AppRadii.radiusLg,
        boxShadow:
            colors.isDark ? AppShadows.none : AppShadows.analyzingImageLight,
      ),
      child: ClipRRect(
        borderRadius: AppRadii.radiusLg,
        child: AspectRatio(
          aspectRatio: 4 / 3,
          child: Stack(
            fit: StackFit.expand,
            children: [
              if (path != null && path.isNotEmpty)
                Image.file(
                  File(path),
                  fit: BoxFit.cover,
                  errorBuilder: (_, _, _) => ColoredBox(
                    color: colors.surfaceContainer,
                    child: Icon(
                      Symbols.image,
                      size: 48,
                      color: colors.outline,
                    ),
                  ),
                )
              else
                ColoredBox(
                  color: colors.surfaceContainer,
                  child: Icon(
                    Symbols.image,
                    size: 48,
                    color: colors.outline,
                  ),
                ),
              DecoratedBox(
                decoration: BoxDecoration(
                  gradient: LinearGradient(
                    begin: Alignment.topCenter,
                    end: Alignment.bottomCenter,
                    colors: [
                      Colors.transparent,
                      colors.accent.withValues(alpha: 0.15),
                      colors.secondary.withValues(alpha: 0.35),
                    ],
                  ),
                ),
              ),
              const Padding(
                padding: EdgeInsets.all(AppSpacing.md),
                child: EchoScanBrackets(
                  bracketSize: EchoScanBracketSize.medium,
                  showScanLine: true,
                ),
              ),
              Positioned(
                top: AppSpacing.md,
                left: AppSpacing.md,
                child: Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: AppSpacing.sm,
                    vertical: AppSpacing.xs,
                  ),
                  decoration: BoxDecoration(
                    color: colors.accent,
                    borderRadius: AppRadii.radiusFull,
                  ),
                  child: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Icon(
                        Symbols.auto_awesome,
                        size: 16,
                        color: colors.onAccent,
                      ),
                      const SizedBox(width: AppSpacing.xs),
                      Text(
                        'AI Scanning',
                        style: AppTypography.labelSm(color: colors.onAccent),
                      ),
                    ],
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
