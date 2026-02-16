import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:sqflite_common_ffi/sqflite_ffi.dart';
import 'package:habit_tracker/main.dart';
import 'package:habit_tracker/database_helper.dart';

void main() {
  setUpAll(() {
    // Initialize FFI for testing
    sqfliteFfiInit();
    databaseFactory = databaseFactoryFfi;
    DatabaseHelper.isTestMode = true;
  });

  testWidgets('Add a habit and verify it appears in the list', (WidgetTester tester) async {
    // Build our app and trigger a frame.
    await tester.pumpWidget(const MyApp());

    // Wait for the initial load
    await tester.pumpAndSettle();

    // Tap the '+' icon and trigger a frame.
    await tester.tap(find.byIcon(Icons.add));
    await tester.pumpAndSettle();

    // Verify dialog
    expect(find.text('New Habit'), findsOneWidget);
    
    // Enter text
    final habitName = 'Test Habit ${DateTime.now().millisecondsSinceEpoch}';
    await tester.enterText(find.byType(TextField), habitName);
    
    // Tap Add
    await tester.tap(find.text('Add'));
    await tester.pumpAndSettle();
    
    // Verify that the habit appears in the list
    expect(find.text(habitName), findsOneWidget);
  });
}
