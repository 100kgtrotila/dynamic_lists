import 'package:flutter_test/flutter_test.dart';
import 'package:dynamic_lists/main.dart';

void main() {
  testWidgets('App launches successfully', (WidgetTester tester) async {
    await tester.pumpWidget(const TodoApp());
    expect(find.text('My Tasks'), findsOneWidget);
  });
}
