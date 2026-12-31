import 'package:echoclass/core/theme/app_colors.dart';
import 'package:echoclass/core/theme/app_theme.dart';
import 'package:echoclass/core/widgets/echo_bottom_sheet.dart';
import 'package:echoclass/core/widgets/echo_button.dart';
import 'package:echoclass/core/widgets/echo_confidence_badge.dart';
import 'package:echoclass/core/widgets/echo_icon_button.dart';
import 'package:echoclass/core/widgets/echo_level_toggle.dart';
import 'package:echoclass/core/widgets/echo_scan_brackets.dart';
import 'package:echoclass/core/widgets/echo_state_card.dart';
import 'package:echoclass/core/widgets/echo_tabs.dart';
import 'package:echoclass/features/dev_preview/presentation/component_preview_screen.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_symbols_icons/symbols.dart';

Widget _wrap(Widget child, {required ThemeData theme, bool disableAnims = false}) {
  return MaterialApp(
    theme: theme,
    home: MediaQuery(
      data: MediaQueryData(
        size: const Size(320, 640),
        disableAnimations: disableAnims,
      ),
      child: Scaffold(
        body: Center(
          child: Padding(
            padding: const EdgeInsets.all(16),
            child: child,
          ),
        ),
      ),
    ),
  );
}

void main() {
  for (final theme in [AppTheme.lightTheme, AppTheme.darkTheme]) {
    final mode = theme.brightness == Brightness.dark ? 'Dark' : 'Light';

    testWidgets('EchoButton primary & secondary >= 48dp ($mode)',
        (tester) async {
      var primaryTaps = 0;
      var secondaryTaps = 0;

      await tester.pumpWidget(
        _wrap(
          Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              EchoButton(
                label: 'Continue',
                onPressed: () => primaryTaps++,
              ),
              const SizedBox(height: 8),
              EchoButton(
                label: 'Next',
                variant: EchoButtonVariant.secondary,
                trailingIcon: Symbols.arrow_forward,
                onPressed: () => secondaryTaps++,
              ),
              const SizedBox(height: 8),
              const EchoButton(label: 'Disabled', onPressed: null),
            ],
          ),
          theme: theme,
        ),
      );

      final primaryBtn = find.widgetWithText(EchoButton, 'Continue');
      final secondaryBtn = find.widgetWithText(EchoButton, 'Next');
      expect(tester.getSize(primaryBtn).height, greaterThanOrEqualTo(48));
      expect(tester.getSize(secondaryBtn).height, greaterThanOrEqualTo(48));

      await tester.tap(primaryBtn);
      await tester.tap(secondaryBtn);
      expect(primaryTaps, 1);
      expect(secondaryTaps, 1);
      expect(tester.takeException(), isNull);
    });

    testWidgets('EchoIconButton variants are 48x48 and toggle ($mode)',
        (tester) async {
      var toggled = false;

      await tester.pumpWidget(
        _wrap(
          StatefulBuilder(
            builder: (context, setState) {
              return Wrap(
                spacing: 8,
                children: [
                  EchoIconButton(
                    icon: Symbols.arrow_back,
                    semanticLabel: 'Back',
                    variant: EchoIconButtonVariant.surface,
                    onPressed: () {},
                  ),
                  EchoIconButton(
                    icon: Symbols.flash_off,
                    semanticLabel: 'Flash',
                    variant: EchoIconButtonVariant.container,
                    selected: toggled,
                    onPressed: () => setState(() => toggled = !toggled),
                  ),
                  EchoIconButton(
                    icon: Symbols.close,
                    semanticLabel: 'Close',
                    variant: EchoIconButtonVariant.glass,
                    onPressed: () {},
                  ),
                ],
              );
            },
          ),
          theme: theme,
        ),
      );

      for (final label in ['Back', 'Flash', 'Close']) {
        final size = tester.getSize(find.bySemanticsLabel(label));
        expect(size.width, greaterThanOrEqualTo(48));
        expect(size.height, greaterThanOrEqualTo(48));
      }

      await tester.tap(find.bySemanticsLabel('Flash'));
      await tester.pumpAndSettle();
      expect(toggled, isTrue);
      expect(tester.takeException(), isNull);
    });

    testWidgets('EchoTabs switches tabs cleanly at 320px ($mode)',
        (tester) async {
      tester.view.physicalSize = const Size(320, 640);
      tester.view.devicePixelRatio = 1;
      addTearDown(tester.view.reset);

      var selected = 0;
      await tester.pumpWidget(
        _wrap(
          StatefulBuilder(
            builder: (context, setState) => EchoTabs(
              tabs: const ['How it works', 'Parts', 'Uses', 'Safety'],
              selectedIndex: selected,
              onSelected: (i) => setState(() => selected = i),
            ),
          ),
          theme: theme,
        ),
      );

      final firstTabSize = tester.getSize(find.bySemanticsLabel('How it works'));
      expect(firstTabSize.width, greaterThanOrEqualTo(48));
      expect(firstTabSize.height, greaterThanOrEqualTo(48));
      await tester.tap(find.text('Parts'));
      await tester.pumpAndSettle();
      expect(selected, 1);
      expect(tester.takeException(), isNull);
    });

    testWidgets('EchoLevelToggle switches Beginner/Advanced ($mode)',
        (tester) async {
      tester.view.physicalSize = const Size(320, 640);
      tester.view.devicePixelRatio = 1;
      addTearDown(tester.view.reset);

      var level = ExplanationLevel.beginner;
      await tester.pumpWidget(
        _wrap(
          StatefulBuilder(
            builder: (context, setState) => EchoLevelToggle(
              value: level,
              onChanged: (next) => setState(() => level = next),
            ),
          ),
          theme: theme,
        ),
      );

      expect(
        tester.getSize(find.bySemanticsLabel('Beginner')).height,
        greaterThanOrEqualTo(48),
      );
      expect(
        tester.getSize(find.bySemanticsLabel('Advanced')).height,
        greaterThanOrEqualTo(48),
      );

      await tester.tap(find.text('Advanced'));
      await tester.pumpAndSettle();
      expect(level, ExplanationLevel.advanced);
      expect(tester.takeException(), isNull);
    });

    testWidgets(
        'EchoConfidenceBadge renders High/Medium/Low with no % or white-on-cyan ($mode)',
        (tester) async {
      await tester.pumpWidget(
        _wrap(
          const Wrap(
            spacing: 8,
            children: [
              EchoConfidenceBadge(level: ConfidenceLevel.high),
              EchoConfidenceBadge(level: ConfidenceLevel.medium),
              EchoConfidenceBadge(level: ConfidenceLevel.low),
            ],
          ),
          theme: theme,
        ),
      );

      expect(find.text('High'), findsOneWidget);
      expect(find.text('Medium'), findsOneWidget);
      expect(find.text('Low'), findsOneWidget);
      expect(find.textContaining('%'), findsNothing);

      final highText = tester.widget<Text>(find.text('High'));
      expect(highText.style?.color, AppColors.onAccent);
      expect(highText.style?.color, isNot(Colors.white));
      expect(tester.takeException(), isNull);
    });

    testWidgets('EchoBottomSheet renders drag handle and child ($mode)',
        (tester) async {
      tester.view.physicalSize = const Size(320, 640);
      tester.view.devicePixelRatio = 1;
      addTearDown(tester.view.reset);

      await tester.pumpWidget(
        _wrap(
          const EchoBottomSheet(
            child: Text('Sheet body content'),
          ),
          theme: theme,
        ),
      );

      expect(find.text('Sheet body content'), findsOneWidget);
      expect(tester.takeException(), isNull);
    });

    testWidgets('EchoScanBrackets renders static when animations disabled ($mode)',
        (tester) async {
      await tester.pumpWidget(
        _wrap(
          const EchoScanBrackets(
            width: 220,
            height: 160,
            showScanLine: true,
          ),
          theme: theme,
          disableAnims: true,
        ),
      );

      await tester.pumpAndSettle();
      expect(find.byType(EchoScanBrackets), findsOneWidget);
      expect(tester.takeException(), isNull);
    });

    testWidgets('EchoStateCard renders Retry action >= 48dp ($mode)',
        (tester) async {
      tester.view.physicalSize = const Size(320, 640);
      tester.view.devicePixelRatio = 1;
      addTearDown(tester.view.reset);

      var retried = false;
      var secondaryTapped = false;

      await tester.pumpWidget(
        _wrap(
          SingleChildScrollView(
            child: EchoStateCard(
              icon: Symbols.hourglass_disabled,
              title: 'Analysis timed out',
              message: 'Please retry.',
              actionLabel: 'Retry',
              onRetry: () => retried = true,
              badge: const EchoConfidenceBadge(level: ConfidenceLevel.low),
              secondaryLabel: 'Cancel',
              onSecondaryPressed: () => secondaryTapped = true,
            ),
          ),
          theme: theme,
        ),
      );

      expect(find.text('Analysis timed out'), findsOneWidget);
      expect(find.text('Low'), findsOneWidget);
      expect(
        tester.getSize(find.widgetWithText(EchoButton, 'Retry')).height,
        greaterThanOrEqualTo(48),
      );
      expect(
        tester.getSize(find.widgetWithText(TextButton, 'Cancel')).height,
        greaterThanOrEqualTo(48),
      );

      await tester.tap(find.text('Retry'));
      await tester.tap(find.text('Cancel'));
      expect(retried, isTrue);
      expect(secondaryTapped, isTrue);
      expect(tester.takeException(), isNull);
    });
  }

  testWidgets('ComponentPreviewScreen renders Light & Dark without overflow at 320px',
      (tester) async {
    tester.view.physicalSize = const Size(320, 640);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);

    await tester.pumpWidget(
      MaterialApp(
        theme: AppTheme.lightTheme,
        darkTheme: AppTheme.darkTheme,
        home: const ComponentPreviewScreen(),
      ),
    );
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 300));

    expect(find.text('Light theme'), findsOneWidget);
    expect(find.text('Dark theme'), findsOneWidget);
    expect(tester.takeException(), isNull);
  });
}
