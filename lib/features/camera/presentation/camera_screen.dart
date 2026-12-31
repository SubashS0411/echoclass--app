import 'dart:math' as math;
import 'dart:ui';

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
import '../../../core/widgets/echo_icon_button.dart';
import '../../../core/widgets/echo_scan_brackets.dart';
import '../../../core/widgets/echo_shutter_button.dart';
import '../../../core/widgets/echo_state_card.dart';
import '../../analyzing/application/analysis_controller.dart';
import '../../states/presentation/system_state_screen.dart';
import '../application/camera_session_controller.dart';
import 'widgets/ai_photo_consent_sheet.dart';
import 'widgets/camera_tips_sheet.dart';

/// Live camera viewfinder matching Stitch `4. Camera` (Light & Dark).
class CameraScreen extends ConsumerStatefulWidget {
  const CameraScreen({super.key});

  @override
  ConsumerState<CameraScreen> createState() => _CameraScreenState();
}

class _CameraScreenState extends ConsumerState<CameraScreen>
    with WidgetsBindingObserver {
  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addObserver(this);
    Future.microtask(() {
      if (mounted) {
        ref.read(cameraSessionControllerProvider.notifier).initialize();
      }
    });
  }

  @override
  void dispose() {
    WidgetsBinding.instance.removeObserver(this);
    super.dispose();
  }

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    if (state == AppLifecycleState.resumed) {
      final session = ref.read(cameraSessionControllerProvider);
      if (session.status == CameraSessionStatus.permissionDenied ||
          session.status == CameraSessionStatus.permissionPermanentlyDenied) {
        ref
            .read(cameraSessionControllerProvider.notifier)
            .initialize(requestPermission: false);
      }
    }
  }

  Future<bool> _ensureAiConsent() async {
    final notifier = ref.read(cameraSessionControllerProvider.notifier);
    if (notifier.hasAcceptedAiPhotoConsent) return true;
    final agreed = await showAiPhotoConsentSheet(context);
    if (!agreed) return false;
    await notifier.acceptAiPhotoConsent();
    return true;
  }

  Future<void> _onScanPressed() async {
    if (!await _ensureAiConsent() || !mounted) return;
    final savedPath = await ref
        .read(cameraSessionControllerProvider.notifier)
        .captureAndPreparePhoto();
    if (savedPath == null || !mounted) return;
    _startAnalysis(savedPath);
  }

  Future<void> _onGalleryPressed() async {
    if (!await _ensureAiConsent() || !mounted) return;
    final savedPath = await ref
        .read(cameraSessionControllerProvider.notifier)
        .pickAndPrepareGalleryPhoto();
    if (savedPath == null || !mounted) return;
    _startAnalysis(savedPath);
  }

  void _startAnalysis(String localPhotoPath) {
    ref
        .read(analysisControllerProvider.notifier)
        .analyzePhoto(localPhotoPath);
    context.push(AppRoutes.analyzing);
  }

  @override
  Widget build(BuildContext context) {
    ref.listen<CameraSessionState>(cameraSessionControllerProvider, (prev, next) {
      final message = next.errorMessage;
      if (message != null &&
          message != prev?.errorMessage &&
          next.status == CameraSessionStatus.ready) {
        final messenger = ScaffoldMessenger.maybeOf(context);
        messenger
          ?..hideCurrentSnackBar()
          ..showSnackBar(
            SnackBar(
              content: Text(message),
              behavior: SnackBarBehavior.floating,
            ),
          );
        ref.read(cameraSessionControllerProvider.notifier).clearError();
      }
    });

    final state = ref.watch(cameraSessionControllerProvider);
    final colors = context.echoColors;
    final canPop = Navigator.of(context).canPop();

    if (state.status == CameraSessionStatus.permissionDenied ||
        state.status == CameraSessionStatus.permissionPermanentlyDenied) {
      final permanentlyDenied =
          state.status == CameraSessionStatus.permissionPermanentlyDenied;
      return SystemStateScreen(
        icon: Symbols.no_photography,
        tone: EchoStateTone.error,
        title: 'Camera access needed',
        message: permanentlyDenied
            ? 'Allow camera permission in Android settings so EchoClass can scan objects.'
            : 'EchoClass needs camera access to scan objects. You can also pick a photo from your gallery.',
        actionLabel: permanentlyDenied ? 'Open settings' : 'Allow camera',
        onAction: () {
          final notifier = ref.read(cameraSessionControllerProvider.notifier);
          if (permanentlyDenied) {
            notifier.openAppSettings();
          } else {
            notifier.initialize(requestPermission: true);
          }
        },
        secondaryLabel: 'Pick from gallery',
        onSecondaryAction: _onGalleryPressed,
        onBack: canPop ? () => context.pop() : null,
      );
    }

    if (state.status == CameraSessionStatus.unavailable) {
      return SystemStateScreen(
        icon: Symbols.videocam_off,
        tone: EchoStateTone.error,
        title: 'Camera unavailable',
        message: state.errorMessage ??
            'Could not start the camera preview. Try again or pick a photo from your gallery.',
        actionLabel: 'Retry',
        onAction: () => ref
            .read(cameraSessionControllerProvider.notifier)
            .initialize(requestPermission: false),
        secondaryLabel: 'Pick from gallery',
        onSecondaryAction: _onGalleryPressed,
        onBack: canPop ? () => context.pop() : null,
      );
    }

    final preview = state.status == CameraSessionStatus.ready
        ? ref.read(cameraServiceProvider).buildPreview()
        : null;
    final scrimColor = colors.isDark
        ? colors.background.withValues(alpha: 0.35)
        : colors.secondary.withValues(alpha: 0.2);
    final viewportBg = colors.isDark ? colors.background : colors.secondary;

    return Scaffold(
      backgroundColor: viewportBg,
      body: Stack(
        fit: StackFit.expand,
        children: [
          if (preview != null)
            FittedBox(
              fit: BoxFit.cover,
              child: SizedBox(
                width: 390,
                height: 693,
                child: preview,
              ),
            )
          else
            ColoredBox(
              color: viewportBg,
              child: Center(
                child: CircularProgressIndicator(
                  valueColor: AlwaysStoppedAnimation<Color>(colors.accent),
                ),
              ),
            ),
          ColoredBox(color: scrimColor),
          SafeArea(
            child: LayoutBuilder(
              builder: (context, constraints) {
                final frameSize = math.min(
                  256.0,
                  math.max(160.0, constraints.maxWidth - 64),
                );
                return Column(
                  children: [
                    Padding(
                      padding: const EdgeInsets.fromLTRB(
                        AppSpacing.md,
                        AppSpacing.lg,
                        AppSpacing.md,
                        0,
                      ),
                      child: Row(
                        mainAxisAlignment: canPop
                            ? MainAxisAlignment.spaceBetween
                            : MainAxisAlignment.end,
                        children: [
                          if (canPop)
                            EchoIconButton(
                              icon: Symbols.close,
                              semanticLabel: 'Close camera',
                              variant: EchoIconButtonVariant.glass,
                              onPressed: () => context.pop(),
                            ),
                          EchoIconButton(
                            icon: state.isFlashOn
                                ? Symbols.flash_on
                                : Symbols.flash_off,
                            semanticLabel: 'Toggle flash',
                            variant: EchoIconButtonVariant.glass,
                            selected: state.isFlashOn,
                            onPressed: state.status == CameraSessionStatus.ready
                                ? () => ref
                                    .read(
                                      cameraSessionControllerProvider.notifier,
                                    )
                                    .toggleFlash()
                                : null,
                          ),
                        ],
                      ),
                    ),
                    Expanded(
                      child: Center(
                        child: Padding(
                          padding: const EdgeInsets.symmetric(
                            horizontal: AppSpacing.lg,
                          ),
                          child: Column(
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              EchoScanBrackets(
                                width: frameSize,
                                height: frameSize,
                                bracketSize: EchoScanBracketSize.large,
                              ),
                              const SizedBox(height: AppSpacing.lg),
                              _GlassHintPill(
                                text: 'Keep the object inside the frame',
                              ),
                            ],
                          ),
                        ),
                      ),
                    ),
                    Padding(
                      padding: const EdgeInsets.fromLTRB(
                        AppSpacing.xl,
                        AppSpacing.md,
                        AppSpacing.xl,
                        AppSpacing.xl,
                      ),
                      child: Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          EchoIconButton(
                            icon: Symbols.photo_library,
                            semanticLabel: 'Open gallery',
                            variant: EchoIconButtonVariant.glass,
                            onPressed:
                                state.isCapturing ? null : _onGalleryPressed,
                          ),
                          EchoShutterButton(
                            isBusy: state.isCapturing,
                            onPressed: state.status == CameraSessionStatus.ready
                                ? _onScanPressed
                                : null,
                          ),
                          EchoIconButton(
                            icon: Symbols.help_outline,
                            semanticLabel: 'Camera tips',
                            variant: EchoIconButtonVariant.glass,
                            onPressed: () => showCameraTipsSheet(context),
                          ),
                        ],
                      ),
                    ),
                  ],
                );
              },
            ),
          ),
        ],
      ),
    );
  }
}

class _GlassHintPill extends StatelessWidget {
  const _GlassHintPill({required this.text});

  final String text;

  @override
  Widget build(BuildContext context) {
    final colors = context.echoColors;
    return ClipRRect(
      borderRadius: AppRadii.radiusFull,
      child: BackdropFilter(
        filter: ImageFilter.blur(sigmaX: 12, sigmaY: 12),
        child: Container(
          padding: const EdgeInsets.symmetric(
            horizontal: AppSpacing.md,
            vertical: AppSpacing.sm,
          ),
          decoration: BoxDecoration(
            color: colors.surface.withValues(alpha: colors.isDark ? 0.8 : 0.85),
            borderRadius: AppRadii.radiusFull,
            border: colors.isDark
                ? Border.all(color: colors.outlineVariant, width: 1)
                : null,
            boxShadow:
                colors.isDark ? AppShadows.none : AppShadows.glassButtonLight,
          ),
          child: Text(
            text,
            textAlign: TextAlign.center,
            style: AppTypography.labelMd(color: colors.onSurface),
          ),
        ),
      ),
    );
  }
}
