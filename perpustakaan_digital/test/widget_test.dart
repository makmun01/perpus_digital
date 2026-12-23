import 'package:flutter_test/flutter_test.dart';
import 'package:perpustakaan_digital/main.dart';

void main() {
  testWidgets('App renders splash screen successfully', (WidgetTester tester) async {
    await tester.pumpWidget(const PerpustakaanDigitalApp());
    expect(find.text('Perpustakaan Digital'), findsOneWidget);
    await tester.pumpAndSettle(const Duration(seconds: 3));
  });
}
