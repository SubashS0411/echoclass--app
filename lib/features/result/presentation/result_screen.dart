import 'dart:io';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_symbols_icons/symbols.dart';

import '../../../core/models/scanned_object.dart';
import '../../../core/router/app_routes.dart';
import '../../../core/theme/app_colors.dart';
import '../../../core/theme/app_radii.dart';
import '../../../core/theme/app_shadows.dart';
import '../../../core/theme/app_spacing.dart';
import '../../../core/theme/app_typography.dart';
import '../../../core/widgets/echo_confidence_badge.dart';
import '../../../core/widgets/echo_icon_button.dart';
import '../../../core/widgets/echo_level_toggle.dart';
import '../../../core/widgets/echo_state_card.dart';
import '../../../core/widgets/echo_tabs.dart';
import '../../analyzing/application/analysis_controller.dart';
import '../../states/presentation/system_state_screen.dart';
import '../application/result_controller.dart';
import 'widgets/not_this_sheet.dart';

/// Identified object result sheet matching Stitch `6. Result` (Light & Dark),
/// with Dark-mode parity fixes (`category` pill + all `parts`) and unbuilt
/// actions (`Ask AI`, `Quiz`, `Save`, `3D View`, read-aloud) hidden for Phase 3.
class ResultScreen extends ConsumerWidget {
  const ResultScreen({super.key});

  void _backToCamera(BuildContext context, WidgetRef ref) {
    ref.read(analysisControllerProvider.notifier).resetToIdle();
    if (context.canPop()) {
      context.pop();
    } else {
      context.go(AppRoutes.camera);
    }
  }

  void _reanalyzeWithAlternative(
    BuildContext context,
    WidgetRef ref,
    String localPhotoPath,
    String altName,
  ) {
    ref.read(analysisControllerProvider.notifier).analyzePhoto(
          localPhotoPath,
          hintName: altName,
        );
    context.pushReplacement(AppRoutes.analyzing);
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final object = ref.watch(analysisControllerProvider).result;
    if (object == null) {
      return SystemStateScreen(
        icon: Symbols.photo_camera,
        tone: EchoStateTone.primary,
        title: 'No scan yet',
        message: 'Take a photo or pick one from your gallery to inspect it.',
        actionLabel: 'Scan an object',
        onAction: () => context.go(AppRoutes.camera),
      );
    }

    final viewState = ref.watch(resultControllerProvider);
    final colors = context.echoColors;
    final sheetBg = colors.surface;
    final heroBg = colors.isDark ? colors.background : colors.secondary;

    return Scaffold(
      backgroundColor: colors.surface,
      body: CustomScrollView(
        slivers: [
          SliverToBoxAdapter(
            child: ColoredBox(
              color: heroBg,
              child: SizedBox(
                height: 256,
                width: double.infinity,
                child: Stack(
                  fit: StackFit.expand,
                  children: [
                    Image.file(
                      File(object.localPhotoPath),
                      fit: BoxFit.cover,
                      errorBuilder: (_, _, _) => ColoredBox(
                        color: colors.surfaceContainer,
                        child: Icon(
                          Symbols.image,
                          size: 48,
                          color: colors.outline,
                        ),
                      ),
                    ),
                    DecoratedBox(
                      decoration: BoxDecoration(
                        gradient: LinearGradient(
                          begin: Alignment.topCenter,
                          end: Alignment.bottomCenter,
                          colors: [
                            heroBg.withValues(alpha: colors.isDark ? 0.55 : 0.45),
                            Colors.transparent,
                          ],
                        ),
                      ),
                    ),
                    SafeArea(
                      bottom: false,
                      child: Align(
                        alignment: Alignment.topLeft,
                        child: Padding(
                          padding: const EdgeInsets.all(AppSpacing.md),
                          child: EchoIconButton(
                            icon: Symbols.arrow_back,
                            semanticLabel: 'Back',
                            variant: EchoIconButtonVariant.glass,
                            onPressed: () => _backToCamera(context, ref),
                          ),
                        ),
                      ),
                    ),
                    // Rounded-top sheet overlap seam matching Stitch `-mt-lg`.
                    Positioned(
                      left: 0,
                      right: 0,
                      bottom: 0,
                      child: Container(
                        height: AppSpacing.lg,
                        decoration: BoxDecoration(
                          color: sheetBg,
                          borderRadius: const BorderRadius.vertical(
                            top: Radius.circular(AppRadii.xl),
                          ),
                          border: colors.isDark
                              ? Border(
                                  top: BorderSide(
                                    color: colors.outlineVariant,
                                    width: 1,
                                  ),
                                )
                              : null,
                          boxShadow: colors.isDark
                              ? AppShadows.none
                              : AppShadows.bottomSheetLight,
                        ),
                        child: Center(
                          child: Container(
                            width: 40,
                            height: 4,
                            decoration: BoxDecoration(
                              color: colors.outlineVariant,
                              borderRadius: AppRadii.radiusFull,
                            ),
                          ),
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ),
          SliverFillRemaining(
            hasScrollBody: false,
            child: ColoredBox(
              color: sheetBg,
              child: SafeArea(
                top: false,
                child: Padding(
                  padding: const EdgeInsets.fromLTRB(
                    AppSpacing.md,
                    AppSpacing.xs,
                    AppSpacing.md,
                    AppSpacing.lg,
                  ),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      // Confidence + AI-generated + Category + "Not this?"
                      Row(
                        crossAxisAlignment: CrossAxisAlignment.center,
                        children: [
                          Expanded(
                            child: Wrap(
                              spacing: AppSpacing.xs,
                              runSpacing: AppSpacing.xs,
                              crossAxisAlignment: WrapCrossAlignment.center,
                              children: [
                                EchoConfidenceBadge(level: object.confidence),
                                Container(
                                  padding: const EdgeInsets.symmetric(
                                    horizontal: AppSpacing.sm,
                                    vertical: AppSpacing.xs,
                                  ),
                                  decoration: BoxDecoration(
                                    color: colors.surfaceContainer,
                                    borderRadius: AppRadii.radiusFull,
                                  ),
                                  child: Text(
                                    'AI-generated',
                                    style: AppTypography.labelSm(
                                      color: colors.onSurfaceContainer,
                                    ),
                                  ),
                                ),
                                if (object.category != null)
                                  Container(
                                    padding: const EdgeInsets.symmetric(
                                      horizontal: AppSpacing.sm,
                                      vertical: AppSpacing.xs,
                                    ),
                                    decoration: BoxDecoration(
                                      color: colors.surfaceContainerLow,
                                      borderRadius: AppRadii.radiusFull,
                                      border: colors.isDark
                                          ? Border.all(
                                              color: colors.outlineVariant,
                                            )
                                          : null,
                                    ),
                                    child: Text(
                                      object.category!,
                                      style: AppTypography.labelSm(
                                        color: colors.outline,
                                      ),
                                    ),
                                  ),
                              ],
                            ),
                          ),
                          TextButton(
                            onPressed: () => showNotThisSheet(
                              context,
                              alternatives: object.alternatives,
                              onSelectAlternative: (alt) =>
                                  _reanalyzeWithAlternative(
                                context,
                                ref,
                                object.localPhotoPath,
                                alt,
                              ),
                              onRetake: () => _backToCamera(context, ref),
                            ),
                            style: TextButton.styleFrom(
                              minimumSize: const Size(
                                AppSpacing.minTouchTarget,
                                AppSpacing.minTouchTarget,
                              ),
                              foregroundColor: colors.primary,
                            ),
                            child: Text(
                              'Not this?',
                              style: AppTypography.labelMd(
                                color: colors.primary,
                              ),
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: AppSpacing.xs),
                      Text(
                        object.name,
                        style: AppTypography.headlineLg(
                          color: colors.onSurface,
                        ),
                      ),
                      const SizedBox(height: AppSpacing.md),
                      EchoLevelToggle(
                        value: viewState.level,
                        onChanged: (next) => ref
                            .read(resultControllerProvider.notifier)
                            .setLevel(next),
                      ),
                      const SizedBox(height: AppSpacing.md),
                      EchoTabs(
                        tabs: const ['How it works', 'Parts', 'Uses', 'Safety'],
                        selectedIndex: viewState.tab.index,
                        onSelected: (index) => ref
                            .read(resultControllerProvider.notifier)
                            .setTab(ResultTab.values[index]),
                      ),
                      const SizedBox(height: AppSpacing.md),
                      _ResultTabPanel(
                        object: object,
                        level: viewState.level,
                        tab: viewState.tab,
                      ),
                      const SizedBox(height: AppSpacing.lg),
                      _AiSafetyFooter(),
                    ],
                  ),
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _ResultTabPanel extends StatelessWidget {
  const _ResultTabPanel({
    required this.object,
    required this.level,
    required this.tab,
  });

  final ScannedObject object;
  final ExplanationLevel level;
  final ResultTab tab;

  @override
  Widget build(BuildContext context) {
    final colors = context.echoColors;

    return switch (tab) {
      ResultTab.howItWorks => Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Text(
              level == ExplanationLevel.beginner
                  ? object.beginnerExplanation
                  : object.advancedExplanation,
              style: AppTypography.bodyMd(color: colors.onSurface),
            ),
            if (object.hasKeySpec) ...[
              const SizedBox(height: AppSpacing.md),
              Container(
                padding: const EdgeInsets.all(AppSpacing.md),
                decoration: BoxDecoration(
                  color: colors.surfaceContainerLow,
                  borderRadius: AppRadii.radiusLg,
                  border: colors.isDark
                      ? Border.all(color: colors.outlineVariant)
                      : null,
                ),
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Expanded(
                      child: Text(
                        object.keySpecLabel!,
                        style: AppTypography.labelMd(color: colors.outline),
                      ),
                    ),
                    const SizedBox(width: AppSpacing.sm),
                    Flexible(
                      child: Text(
                        object.keySpecValue!,
                        textAlign: TextAlign.end,
                        style: AppTypography.titleMd(
                          color: colors.onSurface,
                        ).copyWith(
                          fontFeatures: AppTypography.tabularFeatures,
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ],
        ),
      ResultTab.parts => object.parts.isEmpty
          ? Text(
              'No specific parts were listed for this scan.',
              style: AppTypography.bodyMd(color: colors.outline),
            )
          : Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                for (var i = 0; i < object.parts.length; i++) ...[
                  Container(
                    padding: const EdgeInsets.all(AppSpacing.md),
                    decoration: BoxDecoration(
                      color: colors.surfaceContainerLow,
                      borderRadius: AppRadii.radiusLg,
                      border: colors.isDark
                          ? Border.all(color: colors.outlineVariant)
                          : null,
                    ),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          '${i + 1}. ${object.parts[i].name}',
                          style: AppTypography.titleMd(
                            color: colors.onSurface,
                          ),
                        ),
                        const SizedBox(height: AppSpacing.xs),
                        Text(
                          object.parts[i].description,
                          style: AppTypography.bodySm(color: colors.outline),
                        ),
                      ],
                    ),
                  ),
                  if (i < object.parts.length - 1)
                    const SizedBox(height: AppSpacing.sm),
                ],
              ],
            ),
      ResultTab.uses => object.uses.isEmpty
          ? Text(
              'No practical uses were listed for this scan.',
              style: AppTypography.bodyMd(color: colors.outline),
            )
          : Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                for (final use in object.uses) ...[
                  Padding(
                    padding: const EdgeInsets.only(bottom: AppSpacing.sm),
                    child: Row(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Padding(
                          padding: const EdgeInsets.only(top: 6),
                          child: Container(
                            width: 6,
                            height: 6,
                            decoration: BoxDecoration(
                              color: colors.primary,
                              shape: BoxShape.circle,
                            ),
                          ),
                        ),
                        const SizedBox(width: AppSpacing.sm),
                        Expanded(
                          child: Text(
                            use,
                            style: AppTypography.bodyMd(
                              color: colors.onSurface,
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                ],
              ],
            ),
      ResultTab.safety => Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Container(
              padding: const EdgeInsets.all(AppSpacing.md),
              decoration: BoxDecoration(
                color: colors.warning.withValues(alpha: 0.15),
                borderRadius: AppRadii.radiusLg,
              ),
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Icon(
                    Symbols.warning,
                    size: 20,
                    color: colors.warning,
                  ),
                  const SizedBox(width: AppSpacing.sm),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        for (final note in object.safetyNotes) ...[
                          Text(
                            note,
                            style: AppTypography.bodySm(
                              color: colors.onSurface,
                            ),
                          ),
                          const SizedBox(height: AppSpacing.xs),
                        ],
                        Text(
                          'Always verify all safety steps with an instructor before operating or servicing equipment.',
                          style: AppTypography.labelSm(
                            color: colors.onSurface,
                          ),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
    };
  }
}

class _AiSafetyFooter extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    final colors = context.echoColors;
    return Container(
      padding: const EdgeInsets.all(AppSpacing.sm),
      decoration: BoxDecoration(
        color: colors.surfaceContainerLow,
        borderRadius: AppRadii.radiusMd,
        border: Border.all(color: colors.outlineVariant),
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Icon(
            Symbols.info,
            size: 16,
            color: colors.outline,
          ),
          const SizedBox(width: AppSpacing.sm),
          Expanded(
            child: Text(
              'AI-generated answer. Verify all safety steps with an instructor.',
              style: AppTypography.bodySm(color: colors.outline),
            ),
          ),
        ],
      ),
    );
  }
}
