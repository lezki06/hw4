import 'package:flutter_test/flutter_test.dart';
import 'package:hw4/main.dart';

void main() {
  testWidgets('App initializes smoke test', (WidgetTester tester) async {
    await tester.pumpWidget(const StoreProductApp());
    expect(find.text('Store Barcode Application Initialized'), findsOneWidget);
  });
}
