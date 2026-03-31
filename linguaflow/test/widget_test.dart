import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:linguaflow/main.dart';
import 'package:linguaflow/services/supabase_backend.dart';

void main() {
  testWidgets('shows loading indicator during backend bootstrap', (WidgetTester tester) async {
    final backendCompleter = Completer<SupabaseBackend>();

    await tester.pumpWidget(
      AppBootstrap(backendFutureOverride: backendCompleter.future),
    );
    await tester.pump();

    expect(find.byType(CircularProgressIndicator), findsOneWidget);
  });
}
