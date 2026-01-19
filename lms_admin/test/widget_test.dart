import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:lms_admin/main.dart';

void main() {
  testWidgets('LMS Admin app smoke test', (WidgetTester tester) async {
    await tester.pumpWidget(const LMSAdminApp());
    expect(find.byType(MaterialApp), findsOneWidget);
  });
}
