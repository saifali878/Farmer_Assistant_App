import 'package:flutter_test/flutter_test.dart';
import 'package:farmer_assistant_app/main.dart';

void main() {
  testWidgets('App shows project title', (tester) async {
    await tester.pumpWidget(const FarmerAssistantApp());
    expect(find.text('Farmer Assistant Pro'), findsWidgets);
  });
}