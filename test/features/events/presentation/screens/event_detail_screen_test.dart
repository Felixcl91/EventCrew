import 'package:material_ui/material_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:eventcrew/features/events/domain/entities/event.dart';
import 'package:eventcrew/features/events/domain/entities/event_with_workers.dart';
import 'package:eventcrew/features/events/domain/enums/event_type.dart';
import 'package:eventcrew/features/events/domain/enums/event_status.dart';
import 'package:eventcrew/features/events/presentation/providers/event_providers.dart';
import 'package:eventcrew/features/events/presentation/screens/event_detail_screen.dart';
import 'package:eventcrew/features/workers/domain/entities/worker.dart';

void main() {
  final event = Event(
    id: 1,
    name: 'Montaje de iluminación',
    client: 'Producciones Asturias',
    location: 'Gijón',
    type: EventType.setup,
    startDateTime: DateTime(2027, 1, 20, 8),
    durationMinutes: 480,
    status: EventStatus.pending,
    contactName: 'Carlos García',
    contactPhone: '600123456',
    notes: 'Revisar el material de iluminación',
    createdAt: DateTime(2027, 1, 1),
    updatedAt: DateTime(2027, 1, 1),
  );

  final worker = Worker(
    id: 1,
    firstName: 'Juan',
    lastName: 'García',
    phone: '600123456',
    specialty: 'Montador',
    isActive: false,
    createdAt: DateTime(2027, 1, 1),
    updatedAt: DateTime(2027, 1, 1),
  );

  Future<void> pumpDetail(WidgetTester tester, EventWithWorkers? detail) async {
    await tester.pumpWidget(
      ProviderScope(
        overrides: [eventDetailProvider(1).overrideWith((ref) async => detail)],
        child: const MaterialApp(home: EventDetailScreen(eventId: 1)),
      ),
    );

    await tester.pumpAndSettle();
  }

  group('EventDetailScreen', () {
    testWidgets('shows general event information', (tester) async {
      await pumpDetail(tester, EventWithWorkers(event: event, workers: []));

      expect(find.text('Detalle del evento'), findsOneWidget);
      expect(find.text('Montaje de iluminación'), findsOneWidget);
      expect(find.text('Producciones Asturias'), findsOneWidget);
      expect(find.text('Gijón'), findsOneWidget);
      expect(find.text('Pendiente'), findsOneWidget);
    });

    testWidgets('shows planned schedule and duration', (tester) async {
      await pumpDetail(tester, EventWithWorkers(event: event, workers: []));

      await tester.scrollUntilVisible(find.text('8 h'), 200);

      expect(find.text('20/01/2027 - 08:00'), findsOneWidget);
      expect(find.text('20/01/2027 - 16:00'), findsOneWidget);
      expect(find.text('8 h'), findsOneWidget);
    });

    testWidgets('shows assigned inactive workers', (tester) async {
      await pumpDetail(
        tester,
        EventWithWorkers(event: event, workers: [worker]),
      );

      await tester.scrollUntilVisible(find.text('Juan García'), 200);

      expect(find.text('Trabajadores asignados (1)'), findsOneWidget);
      expect(find.text('Juan García'), findsOneWidget);
      expect(find.text('Montador'), findsOneWidget);
      expect(find.text('Inactivo'), findsOneWidget);
    });

    testWidgets('shows empty worker assignments', (tester) async {
      await pumpDetail(tester, EventWithWorkers(event: event, workers: []));

      await tester.scrollUntilVisible(
        find.text('No hay trabajadores asignados'),
        200,
      );

      expect(find.text('Trabajadores asignados (0)'), findsOneWidget);
      expect(find.text('No hay trabajadores asignados'), findsOneWidget);
    });

    testWidgets('shows missing event message', (tester) async {
      await pumpDetail(tester, null);

      expect(find.text('Evento no encontrado'), findsOneWidget);
    });
  });
}
