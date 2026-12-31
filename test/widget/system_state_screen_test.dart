import 'package:echoclass/core/errors/app_exception.dart';
import 'package:echoclass/core/theme/app_theme.dart';
import 'package:echoclass/features/states/presentation/system_state_screen.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  for (final theme in [AppTheme.lightTheme, AppTheme.darkTheme]) {
    final mode = theme.brightness == Brightness.dark ? 'Dark' : 'Light';

    testWidgets('SystemStateScreen renders low confidence & alternatives ($mode)',
        (tester) async {
      tester.view.physicalSize = const Size(320, 640);
      tester.view.devicePixelRatio = 1;
      addTearDown(tester.view.reset);

      String? chosenAlt;
      var retried = false;

      await tester.pumpWidget(
        MaterialApp(
          theme: theme,
          home: SystemStateScreen.fromFailure(
            failure: const AppException(
              kind: AppFailureKind.lowConfidence,
              title: 'Hard to identify clearly',
              message: 'Move closer and improve lighting.',
              alternatives: ['Relay', 'Contactor'],
            ),
            onPrimaryAction: () => retried = true,
            onAlternativeSelected: (alt) => chosenAlt = alt,
          ),
        ),
      );
      await tester.pumpAndSettle();

      expect(find.text('Low'), findsOneWidget);
      expect(find.textContaining('%'), findsNothing);
      await tester.tap(find.text('Relay'));
      expect(chosenAlt, 'Relay');
      await tester.tap(find.text('Retake photo'));
      expect(retried, isTrue);
      expect(tester.takeException(), isNull);
    });
  }
}
