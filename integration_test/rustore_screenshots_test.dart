import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:integration_test/integration_test.dart';
import 'package:pocket_lighthouse/main.dart' as app;
import 'package:shared_preferences/shared_preferences.dart';

void main() {
  final binding = IntegrationTestWidgetsFlutterBinding.ensureInitialized();

  testWidgets('RuStore phone screenshots', (tester) async {
    SharedPreferences.setMockInitialValues({});
    app.main();
    await tester.pumpAndSettle();
    if (Platform.isAndroid) {
      await binding.convertFlutterSurfaceToImage();
      await tester.pumpAndSettle();
    }

    expect(find.text('First Light'), findsOneWidget);
    await binding.takeScreenshot('01-first-light');

    await tester.tap(find.text('Levels'));
    await tester.pumpAndSettle();
    expect(find.text('0 of 12 completed'), findsOneWidget);
    await binding.takeScreenshot('02-levels');

    final crossingLights = find.text('Crossing Lights');
    await tester.ensureVisible(crossingLights);
    await tester.tap(crossingLights);
    await tester.pumpAndSettle();
    expect(find.text('Crossing Lights'), findsOneWidget);
    await binding.takeScreenshot('03-crossing-lights');
  });
}
