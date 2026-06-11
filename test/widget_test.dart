import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:chess_clock/main.dart';

void main() {
  testWidgets('Chess Clock app renders correctly', (WidgetTester tester) async {
    await tester.pumpWidget(const ChessClockApp());

    // Verify both player areas are rendered with initial time
    expect(find.text('05:00'), findsNWidgets(2));

    // Verify control buttons are present
    expect(find.byIcon(Icons.settings_rounded), findsOneWidget);
    expect(find.byIcon(Icons.pause_rounded), findsOneWidget);
    expect(find.byIcon(Icons.refresh_rounded), findsOneWidget);
  });
}
