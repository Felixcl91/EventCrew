import 'package:flutter_test/flutter_test.dart';
import 'package:eventcrew/app/app.dart';

void main() {
  testWidgets('Home screen displays welcome message', (tester) async {
    await tester.pumpWidget(const EventCrewApp());

    expect(find.text('EventCrew'), findsOneWidget);
    expect(find.text('Bienvenido a EventCrew'), findsOneWidget);
  });
}
