import 'package:flutter_test/flutter_test.dart';
import 'package:integration_test/integration_test.dart';
import 'package:pocket_lighthouse/main.dart' as app;

void main() {
  IntegrationTestWidgetsFlutterBinding.ensureInitialized();

  testWidgets('Pocket Lighthouse launches on the device', (tester) async {
    app.main();
    await tester.pumpAndSettle();

    expect(find.text('Pocket Lighthouse'), findsOneWidget);
  });
}
