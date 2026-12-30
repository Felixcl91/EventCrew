import 'dart:async';

import 'package:material_ui/material_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:eventcrew/features/events/domain/entities/event.dart';
import 'package:eventcrew/features/events/domain/enums/event_type.dart';
import 'package:eventcrew/features/events/domain/enums/event_status.dart';
import 'package:eventcrew/features/events/presentation/providers/event_providers.dart';
import 'package:eventcrew/features/events/presentation/screens/events_screen.dart';
import 'package:eventcrew/features/events/presentation/widgets/event_card.dart';

void main() {
  Event createEvent({int id = 1, String name = 'Montaje de escenario'}) {
    return Event(
      id: id,
      name: name,
      location: 'Oviedo',
      type: EventType.setup,
      startDateTime: DateTime(2027, 1, 15, 9),
      durationMinutes: 120,
      status: EventStatus.pending,
      createdAt: DateTime(2027, 1, 1),
      updatedAt: DateTime(2027, 1, 1),
    );
  }

  Future<void> pumpScreen(
    WidgetTester tester,
    Stream<List<Event>> stream,
  ) async {
    await tester.pumpWidget(
      ProviderScope(
        overrides: [eventsProvider.overrideWith((ref) => stream)],
        child: const MaterialApp(home: EventsScreen()),
      ),
    );
  }

  group('EventsScreen', () {
    testWidgets('displays the screen title', (tester) async {
      await pumpScreen(tester, Stream.value(<Event>[]));

      await tester.pumpAndSettle();

      expect(find.text('Eventos'), findsOneWidget);
    });

    testWidgets('displays a loading indicator', (tester) async {
      final controller = StreamController<List<Event>>();

      addTearDown(() async {
        await controller.close();
      });

      await pumpScreen(tester, controller.stream);
      await tester.pump();

      expect(find.byType(CircularProgressIndicator), findsOneWidget);

      controller.add([]);

      await tester.pumpAndSettle();
    });

    testWidgets('displays the empty state', (tester) async {
      await pumpScreen(tester, Stream.value(<Event>[]));

      await tester.pumpAndSettle();

      expect(find.text('No hay eventos'), findsOneWidget);

      expect(
        find.text('Aquí podrás organizar y consultar todos tus montajes.'),
        findsOneWidget,
      );

      expect(find.byType(EventCard), findsNothing);
    });

    testWidgets('displays an error state', (tester) async {
      await tester.pumpWidget(
        ProviderScope(
          retry: (_, _) => null,
          overrides: [
            eventsProvider.overrideWith(
              (ref) => Stream<List<Event>>.error(StateError('Database error')),
            ),
          ],
          child: const MaterialApp(home: EventsScreen()),
        ),
      );

      await tester.pumpAndSettle();

      expect(find.text('No se pudieron cargar los eventos'), findsOneWidget);

      expect(find.text('Reintentar'), findsOneWidget);
    });

    testWidgets('displays a single event', (tester) async {
      await pumpScreen(tester, Stream.value([createEvent()]));

      await tester.pumpAndSettle();

      expect(find.text('1 evento'), findsOneWidget);
      expect(find.byType(EventCard), findsOneWidget);

      expect(find.text('Montaje de escenario'), findsOneWidget);

      expect(find.text('No hay eventos'), findsNothing);
    });

    testWidgets('displays multiple events', (tester) async {
      await pumpScreen(
        tester,
        Stream.value([
          createEvent(id: 1, name: 'Evento 1'),
          createEvent(id: 2, name: 'Evento 2'),
        ]),
      );

      await tester.pumpAndSettle();

      expect(find.text('2 eventos'), findsOneWidget);
      expect(find.byType(EventCard), findsNWidgets(2));
      expect(find.text('Evento 1'), findsOneWidget);
      expect(find.text('Evento 2'), findsOneWidget);
    });

    testWidgets('updates the list when the stream emits', (tester) async {
      final controller = StreamController<List<Event>>();

      addTearDown(() async {
        await controller.close();
      });

      await pumpScreen(tester, controller.stream);

      controller.add([]);
      await tester.pumpAndSettle();

      expect(find.text('No hay eventos'), findsOneWidget);

      controller.add([createEvent()]);
      await tester.pumpAndSettle();

      expect(find.text('No hay eventos'), findsNothing);
      expect(find.text('1 evento'), findsOneWidget);
      expect(find.byType(EventCard), findsOneWidget);

      controller.add([]);
      await tester.pumpAndSettle();

      expect(find.text('No hay eventos'), findsOneWidget);
      expect(find.byType(EventCard), findsNothing);
    });
  });
}
