// This is a basic Flutter widget test for NoteMirror.

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:note_mirror/main.dart';

void main() {
  testWidgets('NoteMirror app loads and shows library screen',
      (WidgetTester tester) async {
    // Build our app and trigger a frame.
    await tester.pumpWidget(const NoteMirrorApp());

    // Verify that the library screen loads with NoteMirror title
    expect(find.text('NoteMirror'), findsOneWidget);
    expect(find.text('Recent'), findsOneWidget);
    expect(find.text('Notes'), findsOneWidget);
  });
}
