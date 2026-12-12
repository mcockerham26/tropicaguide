import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:tropicalguide/screens/signin_screen.dart';

void main() {
  testWidgets('TropicaGuide displays authentication fields', (tester) async {
    await tester.pumpWidget(MaterialApp(home: SignInScreen()));

    expect(find.byType(TextField), findsAtLeastNWidgets(2));
    expect(find.byIcon(Icons.travel_explore), findsOneWidget);
  });
}
