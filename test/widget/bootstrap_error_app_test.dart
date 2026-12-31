import 'package:echoclass/core/widgets/bootstrap_error_app.dart';
import 'package:echoclass/core/widgets/echo_button.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  testWidgets('BootstrapErrorApp renders message, details, and Retry >= 48dp', (
    tester,
  ) async {
    var retried = false;

    await tester.pumpWidget(
      BootstrapErrorApp(
        message: 'Check your Firebase Android configuration.',
        details: 'Missing google-services.json',
        onRetry: () => retried = true,
      ),
    );

    expect(find.text("Couldn't start EchoClass"), findsOneWidget);
    expect(
      find.text('Check your Firebase Android configuration.'),
      findsOneWidget,
    );
    expect(find.text('Missing google-services.json'), findsOneWidget);

    final retryFinder = find.widgetWithText(EchoButton, 'Retry');
    expect(retryFinder, findsOneWidget);
    expect(tester.getSize(retryFinder).height, greaterThanOrEqualTo(48));

    await tester.tap(retryFinder);
    expect(retried, isTrue);
  });

  testWidgets('BootstrapErrorApp hides details box when details is null', (
    tester,
  ) async {
    await tester.pumpWidget(
      BootstrapErrorApp(
        message: 'Initialization failed.',
        onRetry: () {},
      ),
    );

    expect(find.text('Initialization failed.'), findsOneWidget);
    expect(find.byType(SelectableText), findsNothing);
  });
}
