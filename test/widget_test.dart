import 'package:flutter_test/flutter_test.dart';

import 'package:banki_app/main.dart';

void main() {
  testWidgets('Banki app loads the home screen', (WidgetTester tester) async {
    await tester.pumpWidget(const BankiApp());

    expect(find.text('Hello, Malak'), findsOneWidget);
    expect(find.text('Special offers for you'), findsOneWidget);
  });
}
