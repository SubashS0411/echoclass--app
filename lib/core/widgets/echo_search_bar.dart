import 'package:flutter/material.dart';
import 'package:material_symbols_icons/symbols.dart';

import '../theme/app_colors.dart';
import '../theme/app_radii.dart';
import '../theme/app_shadows.dart';
import '../theme/app_spacing.dart';
import '../theme/app_typography.dart';

/// Pill-shaped search input matching Stitch Home (`min-h: 48px`, `rounded-full`).
class EchoSearchBar extends StatefulWidget {
  const EchoSearchBar({
    super.key,
    required this.controller,
    this.placeholder = 'Search motors, circuits, labs...',
    this.semanticLabel = 'Search scanned objects',
    this.onChanged,
    this.onClear,
  });

  final TextEditingController controller;
  final String placeholder;
  final String semanticLabel;
  final ValueChanged<String>? onChanged;
  final VoidCallback? onClear;

  @override
  State<EchoSearchBar> createState() => _EchoSearchBarState();
}

class _EchoSearchBarState extends State<EchoSearchBar> {
  final FocusNode _focusNode = FocusNode();
  bool _focused = false;

  @override
  void initState() {
    super.initState();
    _focusNode.addListener(_handleFocusChange);
    widget.controller.addListener(_handleTextChange);
  }

  void _handleFocusChange() {
    if (_focused != _focusNode.hasFocus) {
      setState(() => _focused = _focusNode.hasFocus);
    }
  }

  void _handleTextChange() {
    if (mounted) setState(() {});
  }

  @override
  void didUpdateWidget(covariant EchoSearchBar oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.controller != widget.controller) {
      oldWidget.controller.removeListener(_handleTextChange);
      widget.controller.addListener(_handleTextChange);
    }
  }

  @override
  void dispose() {
    _focusNode.removeListener(_handleFocusChange);
    widget.controller.removeListener(_handleTextChange);
    _focusNode.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final colors = context.echoColors;
    final hasText = widget.controller.text.isNotEmpty;

    final borderColor = _focused
        ? colors.primary
        : (colors.isDark ? colors.outlineVariant : Colors.transparent);

    return Semantics(
      label: widget.semanticLabel,
      child: Container(
        constraints: const BoxConstraints(minHeight: AppSpacing.minTouchTarget),
        decoration: BoxDecoration(
          color: colors.surface,
          borderRadius: AppRadii.radiusFull,
          border: Border.all(color: borderColor, width: 1),
          boxShadow: colors.isDark ? AppShadows.none : AppShadows.searchLight,
        ),
        child: Row(
          children: [
            Padding(
              padding: const EdgeInsets.only(left: AppSpacing.md),
              child: Icon(
                Symbols.search,
                size: 20,
                color: colors.outline,
              ),
            ),
            Expanded(
              child: TextField(
                controller: widget.controller,
                focusNode: _focusNode,
                onChanged: widget.onChanged,
                textInputAction: TextInputAction.search,
                style: AppTypography.bodyMd(color: colors.onSurface),
                cursorColor: colors.primary,
                decoration: InputDecoration(
                  hintText: widget.placeholder,
                  hintStyle: AppTypography.bodyMd(color: colors.outline),
                  isDense: true,
                  contentPadding: EdgeInsets.only(
                    left: AppSpacing.md - 4,
                    right: hasText ? AppSpacing.xs : AppSpacing.md,
                    top: 14,
                    bottom: 14,
                  ),
                  border: InputBorder.none,
                  enabledBorder: InputBorder.none,
                  focusedBorder: InputBorder.none,
                ),
              ),
            ),
            if (hasText)
              SizedBox(
                width: AppSpacing.minTouchTarget,
                height: AppSpacing.minTouchTarget,
                child: IconButton(
                  tooltip: 'Clear search',
                  onPressed: () {
                    widget.controller.clear();
                    widget.onChanged?.call('');
                    widget.onClear?.call();
                  },
                  icon: Icon(
                    Symbols.close,
                    size: 18,
                    color: colors.outline,
                  ),
                ),
              ),
          ],
        ),
      ),
    );
  }
}
