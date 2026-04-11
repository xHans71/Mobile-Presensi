// test/widget_test.dart
// Basic smoke test untuk aplikasi AbsenQu.xHans71.

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:attendance_app/main.dart';

void main() {
  testWidgets('App launches without errors', (WidgetTester tester) async {
    // Build our app and trigger a frame.
    await tester.pumpWidget(const AbsensiApp());

    // Verify the app renders something.
    expect(find.byType(MaterialApp), findsOneWidget);
  });
}
