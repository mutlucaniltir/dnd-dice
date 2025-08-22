// This is a basic Flutter widget test.
//
// To perform an interaction with a widget in your test, use the WidgetTester
// utility in the flutter_test package. For example, you can send tap and scroll
// gestures. You can also use WidgetTester to find child widgets in the widget
// tree, read text, and verify that the values of widget properties are correct.

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:dnd_dice_companion/main.dart';

void main() {
  testWidgets('D&D Dice Companion smoke test', (WidgetTester tester) async {
    // Build our app and trigger a frame.
    await tester.pumpWidget(const DnDDiceCompanionApp());

    // Verify that our app loads with the dice roller screen.
    expect(find.text('D&D Dice Roller'), findsOneWidget);
    expect(find.text('Roll your first die!'), findsOneWidget);

    // Verify dice selection is present
    expect(find.text('Select Dice'), findsOneWidget);
  });
}
