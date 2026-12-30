import 'package:material_ui/material_ui.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:eventcrew/features/events/domain/entities/event.dart';
import 'package:eventcrew/features/events/domain/enums/event_type.dart';
import 'package:eventcrew/features/events/domain/enums/event_status.dart';
import 'package:eventcrew/features/events/presentation/widgets/event_card.dart';

void main() {
  Event createEvent({
    String? client,
    EventType type = EventType.setup,
    EventStatus status = EventStatus.pending,
    DateTime? startDateTime,
    int durationMinutes = 120,
  }) {
    return Event(
      id: 1,
      name: 'Montaje de escenario',
      client: client,
      location: 'Oviedo',
      type: type,
      startDateTime: startDateTime ?? DateTime(2027, 1, 15, 9),
      durationMinutes: durationMinutes,
      status: status,
      createdAt: DateTime(2027, 1, 1),
      updatedAt: DateTime(2027, 1, 1),
    );
  }

  Future<void> pumpCard(
    WidgetTester tester,
    Event event, {
    VoidCallback? onTap,
  }) async {
    await tester.pumpWidget(
      MaterialApp(
        home: Scaffold(
          body: EventCard(event: event, onTap: onTap),
        ),
      ),
    );
  }

  group('EventCard', () {
    testWidgets('displays the main event information', (tester) async {
      await pumpCard(tester, createEvent());

      expect(find.text('Montaje de escenario'), findsOneWidget);
      expect(find.text('Oviedo'), findsOneWidget);
      expect(find.text('15/01/2027'), findsOneWidget);
      expect(find.text('09:00 - 11:00'), findsOneWidget);
      expect(find.text('Montaje'), findsOneWidget);
      expect(find.text('Pendiente'), findsOneWidget);
    });

    testWidgets('displays the client when provided', (tester) async {
      await pumpCard(tester, createEvent(client: 'Eventos Asturias'));

      expect(find.text('Eventos Asturias'), findsOneWidget);
    });

    testWidgets('does not display an empty client', (tester) async {
      await pumpCard(tester, createEvent(client: '   '));

      expect(find.text('   '), findsNothing);
    });

    testWidgets('displays the end date for overnight events', (tester) async {
      await pumpCard(
        tester,
        createEvent(
          startDateTime: DateTime(2027, 1, 15, 23),
          durationMinutes: 180,
        ),
      );

      expect(find.text('15/01/2027'), findsOneWidget);
      expect(find.text('23:00 - 16/01/2027 02:00'), findsOneWidget);
    });

    testWidgets('displays the correct event type labels', (tester) async {
      const labels = {
        EventType.setup: 'Montaje',
        EventType.teardown: 'Desmontaje',
        EventType.other: 'Otro',
      };

      for (final entry in labels.entries) {
        await pumpCard(tester, createEvent(type: entry.key));

        expect(find.text(entry.value), findsOneWidget);
      }
    });

    testWidgets('displays the correct event status labels', (tester) async {
      const labels = {
        EventStatus.pending: 'Pendiente',
        EventStatus.inProgress: 'En curso',
        EventStatus.completed: 'Completado',
        EventStatus.cancelled: 'Cancelado',
      };

      for (final entry in labels.entries) {
        await pumpCard(tester, createEvent(status: entry.key));

        expect(find.text(entry.value), findsOneWidget);
      }
    });

    testWidgets('calls onTap when the card is tapped', (tester) async {
      var tapCount = 0;

      await pumpCard(tester, createEvent(), onTap: () => tapCount++);

      expect(find.byIcon(Icons.chevron_right), findsOneWidget);

      await tester.tap(find.text('Montaje de escenario'));
      await tester.pumpAndSettle();

      expect(tapCount, 1);
    });

    testWidgets('hides the chevron when onTap is null', (tester) async {
      await pumpCard(tester, createEvent());

      expect(find.byIcon(Icons.chevron_right), findsNothing);
    });
  });
}
