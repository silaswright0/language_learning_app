import 'package:flutter_test/flutter_test.dart';

import 'package:linguaflow/main.dart';

void main() {
  testWidgets('shows config error without Supabase defines', (WidgetTester tester) async {
    await tester.pumpWidget(const AppBootstrap());
    await tester.pumpAndSettle();

    expect(find.textContaining('Missing Supabase config'), findsOneWidget);
  });
}
