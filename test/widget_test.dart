import 'package:flutter_test/flutter_test.dart';

import 'package:opora_mobile/app.dart';

void main() {
  testWidgets('App renders', (WidgetTester tester) async {
    await tester.pumpWidget(const OporaApp());

    expect(find.text('Opora Mobile'), findsOneWidget);
  });
}
