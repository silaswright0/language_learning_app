import 'package:flutter_test/flutter_test.dart';

import 'package:linguaflow/main.dart';

void main() {
  testWidgets('builds bootstrap widget', (WidgetTester tester) async {
    await tester.pumpWidget(const AppBootstrap());
    expect(find.byType(AppBootstrap), findsOneWidget);
  });
}
