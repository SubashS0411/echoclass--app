import 'package:flutter/material.dart';
import 'package:material_symbols_icons/symbols.dart';

import '../../../core/theme/app_colors.dart';
import '../../../core/theme/app_radii.dart';
import '../../../core/theme/app_spacing.dart';
import '../../../core/theme/app_theme.dart';
import '../../../core/theme/app_typography.dart';
import '../../../core/widgets/echo_bottom_sheet.dart';
import '../../../core/widgets/echo_button.dart';
import '../../../core/widgets/echo_confidence_badge.dart';
import '../../../core/widgets/echo_icon_button.dart';
import '../../../core/widgets/echo_level_toggle.dart';
import '../../../core/widgets/echo_scan_brackets.dart';
import '../../../core/widgets/echo_state_card.dart';
import '../../../core/widgets/echo_tabs.dart';

/// Debug-only showcase displaying every Phase 2 reusable widget in both
/// Light and Dark Material 3 themes.
class ComponentPreviewScreen extends StatelessWidget {
  const ComponentPreviewScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: SafeArea(
        child: SingleChildScrollView(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Theme(
                data: AppTheme.lightTheme,
                child: const _PreviewSection(sectionTitle: 'Light theme'),
              ),
              Theme(
                data: AppTheme.darkTheme,
                child: const _PreviewSection(sectionTitle: 'Dark theme'),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _PreviewSection extends StatefulWidget {
  const _PreviewSection({required this.sectionTitle});

  final String sectionTitle;

  @override
  State<_PreviewSection> createState() => _PreviewSectionState();
}

class _PreviewSectionState extends State<_PreviewSection> {
  int _selectedTab = 0;
  ExplanationLevel _level = ExplanationLevel.beginner;
  bool _flashOn = false;
  int _retryCount = 0;

  void _notify(String message) {
    final messenger = ScaffoldMessenger.maybeOf(context);
    if (messenger == null) return;
    messenger
      ..hideCurrentSnackBar()
      ..showSnackBar(
        SnackBar(
          content: Text(message),
          behavior: SnackBarBehavior.floating,
        ),
      );
  }

  @override
  Widget build(BuildContext context) {
    final colors = context.echoColors;

    return ColoredBox(
      color: colors.background,
      child: Center(
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 480),
          child: Padding(
            padding: const EdgeInsets.all(AppSpacing.md),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Text(
                  'EchoClass · Component preview',
                  style: AppTypography.labelMd(color: colors.primary),
                ),
                const SizedBox(height: AppSpacing.xs),
                Text(
                  widget.sectionTitle,
                  style: AppTypography.headlineLg(color: colors.onBackground),
                ),
                const SizedBox(height: AppSpacing.lg),

                // Buttons
                const _GroupHeader('Buttons'),
                const SizedBox(height: AppSpacing.sm),
                EchoButton(
                  label: 'Primary button',
                  onPressed: () => _notify('${widget.sectionTitle}: Primary'),
                ),
                const SizedBox(height: AppSpacing.sm),
                EchoButton(
                  label: 'Secondary button',
                  variant: EchoButtonVariant.secondary,
                  trailingIcon: Symbols.arrow_forward,
                  onPressed: () => _notify('${widget.sectionTitle}: Secondary'),
                ),
                const SizedBox(height: AppSpacing.sm),
                Row(
                  children: [
                    Expanded(
                      child: EchoButton(
                        label: 'Disabled',
                        onPressed: null,
                      ),
                    ),
                    const SizedBox(width: AppSpacing.sm),
                    Expanded(
                      child: EchoButton(
                        label: 'Loading',
                        isLoading: true,
                        onPressed: () {},
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: AppSpacing.lg),

                // Icon buttons (surface, container, glass, selected)
                const _GroupHeader('Icon buttons'),
                const SizedBox(height: AppSpacing.sm),
                Wrap(
                  spacing: AppSpacing.sm,
                  runSpacing: AppSpacing.sm,
                  children: [
                    EchoIconButton(
                      icon: Symbols.arrow_back,
                      semanticLabel: 'Back',
                      variant: EchoIconButtonVariant.surface,
                      onPressed: () => _notify('Back pressed'),
                    ),
                    EchoIconButton(
                      icon: _flashOn ? Symbols.flash_on : Symbols.flash_off,
                      semanticLabel: 'Toggle flash',
                      variant: EchoIconButtonVariant.container,
                      selected: _flashOn,
                      onPressed: () => setState(() => _flashOn = !_flashOn),
                    ),
                    EchoIconButton(
                      icon: Symbols.close,
                      semanticLabel: 'Close camera',
                      variant: EchoIconButtonVariant.glass,
                      onPressed: () => _notify('Close pressed'),
                    ),
                    EchoIconButton(
                      icon: Symbols.photo_library,
                      semanticLabel: 'Open gallery',
                      variant: EchoIconButtonVariant.glass,
                      onPressed: () => _notify('Gallery pressed'),
                    ),
                  ],
                ),
                const SizedBox(height: AppSpacing.lg),

                // Tabs
                const _GroupHeader('Tabs'),
                const SizedBox(height: AppSpacing.sm),
                EchoTabs(
                  tabs: const ['How it works', 'Parts', 'Uses', 'Safety'],
                  selectedIndex: _selectedTab,
                  onSelected: (idx) => setState(() => _selectedTab = idx),
                ),
                const SizedBox(height: AppSpacing.lg),

                // Beginner / Advanced toggle
                const _GroupHeader('Beginner / Advanced toggle'),
                const SizedBox(height: AppSpacing.sm),
                EchoLevelToggle(
                  value: _level,
                  onChanged: (next) => setState(() => _level = next),
                ),
                const SizedBox(height: AppSpacing.lg),

                // Confidence badges
                const _GroupHeader('Confidence badges'),
                const SizedBox(height: AppSpacing.sm),
                const Wrap(
                  spacing: AppSpacing.sm,
                  runSpacing: AppSpacing.sm,
                  children: [
                    EchoConfidenceBadge(level: ConfidenceLevel.high),
                    EchoConfidenceBadge(level: ConfidenceLevel.medium),
                    EchoConfidenceBadge(level: ConfidenceLevel.low),
                  ],
                ),
                const SizedBox(height: AppSpacing.lg),

                // Scan corner brackets + scan line
                const _GroupHeader('Scan corner brackets'),
                const SizedBox(height: AppSpacing.sm),
                Center(
                  child: DecoratedBox(
                    decoration: BoxDecoration(
                      color: colors.surfaceContainerLow,
                      borderRadius: AppRadii.radiusLg,
                      border: Border.all(color: colors.outlineVariant),
                    ),
                    child: const Padding(
                      padding: EdgeInsets.all(AppSpacing.md),
                      child: EchoScanBrackets(
                        width: 220,
                        height: 160,
                        bracketSize: EchoScanBracketSize.medium,
                        showScanLine: true,
                      ),
                    ),
                  ),
                ),
                const SizedBox(height: AppSpacing.lg),

                // Bottom sheet surface
                const _GroupHeader('Bottom sheet'),
                const SizedBox(height: AppSpacing.sm),
                ClipRRect(
                  borderRadius: AppRadii.radiusLg,
                  child: EchoBottomSheet(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          'Sheet surface',
                          style: AppTypography.titleLg(color: colors.onSurface),
                        ),
                        const SizedBox(height: AppSpacing.xs),
                        Text(
                          'Rounded-top container with drag handle and theme-aware elevation.',
                          style: AppTypography.bodyMd(color: colors.outline),
                        ),
                      ],
                    ),
                  ),
                ),
                const SizedBox(height: AppSpacing.lg),

                // State card with Retry
                const _GroupHeader('State card'),
                const SizedBox(height: AppSpacing.sm),
                EchoStateCard(
                  icon: Symbols.hourglass_disabled,
                  tone: EchoStateTone.error,
                  title: 'Analysis timed out',
                  message:
                      'The AI engine took too long to respond. Retries: $_retryCount.',
                  actionLabel: 'Retry',
                  onRetry: () => setState(() => _retryCount++),
                  secondaryLabel: 'Go back',
                  onSecondaryPressed: () => _notify('Secondary action pressed'),
                ),
                const SizedBox(height: AppSpacing.md),
                EchoStateCard(
                  icon: Symbols.center_focus_weak,
                  tone: EchoStateTone.warning,
                  badge: const EchoConfidenceBadge(level: ConfidenceLevel.low),
                  title: 'Hard to identify clearly',
                  message:
                      'Move closer, improve lighting, and keep the object inside the brackets.',
                  actionLabel: 'Retry',
                  onRetry: () => setState(() => _retryCount++),
                ),
                const SizedBox(height: AppSpacing.md),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class _GroupHeader extends StatelessWidget {
  const _GroupHeader(this.title);

  final String title;

  @override
  Widget build(BuildContext context) {
    final colors = context.echoColors;
    return Text(
      title,
      style: AppTypography.titleMd(color: colors.outline),
    );
  }
}
