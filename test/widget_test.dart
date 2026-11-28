
import 'package:flutter_test/flutter_test.dart';
import 'package:ledgerly/app/app.dart';

void main() {
  testWidgets('Ledgerly app launches successfully', (WidgetTester tester) async {
    await tester.pumpWidget(const LedgerlyApp());

    expect(find.text('Welcome to Ledgerly'), findsOneWidget);
  });
}
