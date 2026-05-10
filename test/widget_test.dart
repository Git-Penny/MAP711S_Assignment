import 'package:flutter_test/flutter_test.dart';
import 'package:valentines_garage/main.dart';
import 'package:flutter/material.dart';

void main() {
  testWidgets('Garage app loads correctly', (WidgetTester tester) async {
    await tester.pumpWidget(const ValentinesGarageApp());

    expect(find.byType(MaterialApp), findsOneWidget);
    expect(find.text("Valentine's Garage"), findsOneWidget);
  });
}