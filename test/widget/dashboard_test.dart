import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:datawatch/shared/widgets/cards.dart';

void main() {
  testWidgets('DwEmptyState renders title and message', (tester) async {
    await tester.pumpWidget(const MaterialApp(
      home: Scaffold(
        body: DwEmptyState(
            icon: Icons.history, title: 'Empty', message: 'Nothing yet'),
      ),
    ));
    expect(find.text('Empty'), findsOneWidget);
    expect(find.text('Nothing yet'), findsOneWidget);
  });

  testWidgets('DwSectionHeader renders title', (tester) async {
    await tester.pumpWidget(const MaterialApp(
      home: Scaffold(body: DwSectionHeader('Reports')),
    ));
    expect(find.text('Reports'), findsOneWidget);
  });
}
