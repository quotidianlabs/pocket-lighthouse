import 'package:flutter_test/flutter_test.dart';
import 'package:pocket_lighthouse/main.dart' as app;

void main() {
  testWidgets('The app entry point shows Pocket Lighthouse', (tester) async {
    app.main();
    await tester.pumpAndSettle();

    expect(find.text('Pocket Lighthouse'), findsOneWidget);
  });
}
