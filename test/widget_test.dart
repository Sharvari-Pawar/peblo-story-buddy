import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:peblo_story_buddy/main.dart';

void main() {
  testWidgets('App load test', (WidgetTester tester) async {
    // Build our app and trigger a frame.
    await tester.pumpWidget(const PebloStoryBuddyApp());

    // Verify that our app opens successfully
    expect(find.byType(MaterialApp), findsOneWidget);
  });
}