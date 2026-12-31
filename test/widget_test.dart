import 'package:echoclass/app.dart';
import 'package:echoclass/core/constants/app_assets.dart';
import 'package:echoclass/core/providers/firebase_providers.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';

void main() {
  testWidgets('EchoClassApp renders Home Dashboard root route', (tester) async {
    tester.view.physicalSize = const Size(390, 884);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);

    SharedPreferences.setMockInitialValues({});
    final prefs = await SharedPreferences.getInstance();

    await tester.pumpWidget(
      ProviderScope(
        overrides: [
          sharedPreferencesProvider.overrideWithValue(prefs),
        ],
        child: const EchoClassApp(),
      ),
    );
    await tester.pumpAndSettle();

    expect(find.text('Scan an object'), findsAtLeastNWidgets(1));
    expect(find.text('Recent scans'), findsOneWidget);
    expect(find.text('Home'), findsOneWidget);
    expect(find.text('Notebook'), findsOneWidget);
    expect(find.text('Quiz'), findsOneWidget);
    expect(find.text('Profile'), findsOneWidget);
  });

  test('bundled Onboarding hero asset loads from rootBundle', () async {
    TestWidgetsFlutterBinding.ensureInitialized();
    final data = await rootBundle.load(AppAssets.motor3dLavender);
    expect(data.lengthInBytes, greaterThan(0));
  });
}
