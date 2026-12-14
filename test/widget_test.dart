
import 'package:flutter_test/flutter_test.dart';
import 'package:my_digital_life/main.dart';

void main() {
  testWidgets('My Digital Life app loads', (WidgetTester tester) async {
    await tester.pumpWidget(const MyDigitalLifeApp());

    expect(find.text('My Digital Life'), findsOneWidget);
  });
}
