import 'package:drift/native.dart';
import 'package:material_ui/material_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';
import 'package:eventcrew/core/database/app_database.dart';
import 'package:eventcrew/core/database/database_provider.dart';
import 'package:eventcrew/features/events/domain/entities/event.dart';
import 'package:eventcrew/features/events/domain/enums/event_type.dart';
import 'package:eventcrew/features/events/domain/enums/event_status.dart';
import 'package:eventcrew/features/events/presentation/screens/event_form_screen.dart';

void main() {
  late AppDatabase database;

  setUp(() {
    database = AppDatabase(NativeDatabase.memory());
  });

  tearDown(() async {
    await database.close();
  });

  Finder field(String label) {
    return find.widgetWithText(TextFormField, label);
  }

  Future<void> pumpForm(
    WidgetTester tester, {
    Event? event,
    List<int> initialWorkerIds = const [],
  }) async {
    final router = GoRouter(
      initialLocation: '/',
      routes: [
        GoRoute(
          path: '/',
          builder: (context, state) => Scaffold(
            body: Center(
              child: FilledButton(
                onPressed: () => context.push('/form'),
                child: const Text('Abrir formulario'),
              ),
            ),
          ),
        ),
        GoRoute(
          path: '/form',
          builder: (context, state) =>
              EventFormScreen(event: event, initialWorkerIds: initialWorkerIds),
        ),
      ],
    );

    addTearDown(router.dispose);

    await tester.pumpWidget(
      ProviderScope(
        overrides: [appDatabaseProvider.overrideWithValue(database)],
        child: MaterialApp.router(routerConfig: router),
      ),
    );

    await tester.pumpAndSettle();

    await tester.tap(find.text('Abrir formulario'));
    await tester.pumpAndSettle();
  }

  Future<void> scrollTo(WidgetTester tester, Finder finder) async {
    await tester.scrollUntilVisible(
      finder,
      200,
      scrollable: find.byType(Scrollable).first,
    );

    await tester.pumpAndSettle();
  }

  Future<void> submit(WidgetTester tester) async {
    final button = find.widgetWithText(FilledButton, 'Guardar evento');

    await scrollTo(tester, button);
    await tester.tap(button);
    await tester.pumpAndSettle();
  }

  group('EventFormScreen', () {
    testWidgets('displays the creation form', (tester) async {
      await pumpForm(tester);

      expect(find.text('Nuevo evento'), findsOneWidget);
      expect(field('Nombre del evento *'), findsOneWidget);
      expect(field('Cliente'), findsOneWidget);
      expect(field('Ubicación *'), findsOneWidget);
    });

    testWidgets('uses setup as the default event type', (tester) async {
      await pumpForm(tester);

      final dropdown = find.byType(DropdownButtonFormField<EventType>);

      await scrollTo(tester, dropdown);

      final state = tester.state<FormFieldState<EventType>>(dropdown);

      expect(state.value, EventType.setup);
    });

    testWidgets('uses 60 minutes as the default duration', (tester) async {
      await pumpForm(tester);

      final duration = field('Duración en minutos *');

      await scrollTo(tester, duration);

      final widget = tester.widget<TextFormField>(duration);

      expect(widget.controller!.text, '60');
    });

    testWidgets('rejects an empty form', (tester) async {
      await pumpForm(tester);

      await submit(tester);

      expect(find.text('Nuevo evento'), findsOneWidget);

      final events = await tester.runAsync(
        () => database.eventsDao.getAllEvents(),
      );

      expect(events, isEmpty);
    });

    testWidgets('rejects an invalid duration', (tester) async {
      await pumpForm(tester);

      final duration = field('Duración en minutos *');

      await scrollTo(tester, duration);
      await tester.enterText(duration, '0');
      await tester.pumpAndSettle();

      expect(
        find.text('Introduce un número entero mayor que cero'),
        findsOneWidget,
      );
    });

    testWidgets('rejects an invalid contact phone', (tester) async {
      await pumpForm(tester);

      final phone = field('Teléfono de contacto');

      await scrollTo(tester, phone);
      await tester.enterText(phone, 'abc');
      await tester.pumpAndSettle();

      expect(find.text('Introduce un teléfono válido'), findsOneWidget);
    });

    testWidgets('preloads an existing event', (tester) async {
      final event = Event(
        id: 1,
        name: 'Montaje de escenario',
        client: 'Cliente de prueba',
        location: 'Oviedo',
        type: EventType.setup,
        startDateTime: DateTime(2027, 1, 15, 23),
        durationMinutes: 120,
        status: EventStatus.pending,
        createdAt: DateTime(2027, 1, 1),
        updatedAt: DateTime(2027, 1, 1),
      );

      await pumpForm(tester, event: event);

      expect(find.text('Editar evento'), findsOneWidget);
      expect(find.text('Montaje de escenario'), findsOneWidget);
      expect(find.text('Cliente de prueba'), findsOneWidget);
      expect(find.text('Oviedo'), findsOneWidget);
    });

    testWidgets('calculates the end time across midnight', (tester) async {
      final event = Event(
        id: 1,
        name: 'Montaje nocturno',
        location: 'Oviedo',
        type: EventType.setup,
        startDateTime: DateTime(2027, 1, 15, 23),
        durationMinutes: 120,
        status: EventStatus.pending,
        createdAt: DateTime(2027, 1, 1),
        updatedAt: DateTime(2027, 1, 1),
      );

      await pumpForm(tester, event: event);

      final duration = field('Duración en minutos *');

      await scrollTo(tester, duration);

      await tester.enterText(duration, '180');
      await tester.pumpAndSettle();

      final preview = find.text('16/01/2027 - 02:00');

      await scrollTo(tester, preview);

      expect(preview, findsOneWidget);
    });

    testWidgets('creates and persists a valid event', (tester) async {
      await pumpForm(tester);

      await tester.enterText(
        field('Nombre del evento *'),
        'Montaje de escenario',
      );

      await tester.enterText(field('Ubicación *'), 'Oviedo');

      final button = find.widgetWithText(FilledButton, 'Guardar evento');

      await scrollTo(tester, button);

      await tester.runAsync(() async {
        await tester.tap(button);

        await database.eventsDao.getAllEvents();
      });

      await tester.pumpAndSettle();

      final events = await tester.runAsync(
        () => database.eventsDao.getAllEvents(),
      );

      expect(events, hasLength(1));

      final event = events!.single;

      expect(event.name, 'Montaje de escenario');
      expect(event.location, 'Oviedo');
      expect(event.type, 'setup');
      expect(event.status, 'pending');
      expect(event.durationMinutes, 60);
      expect(event.client, isNull);
      expect(event.contactName, isNull);
      expect(event.contactPhone, isNull);
      expect(event.notes, isNull);
    });

    testWidgets('preloads assigned workers when editing', (tester) async {
      final event = Event(
        id: 1,
        name: 'Montaje de escenario',
        location: 'Oviedo',
        type: EventType.setup,
        startDateTime: DateTime(2027, 1, 15, 9),
        durationMinutes: 480,
        status: EventStatus.pending,
        createdAt: DateTime(2027, 1, 1),
        updatedAt: DateTime(2027, 1, 1),
      );

      await pumpForm(tester, event: event, initialWorkerIds: [1, 2]);

      await tester.scrollUntilVisible(
        find.text('2 trabajadores seleccionados'),
        200,
        scrollable: find.byType(Scrollable).first,
      );

      await tester.pumpAndSettle();

      expect(find.text('2 trabajadores seleccionados'), findsOneWidget);

      expect(find.text('Modificar selección'), findsOneWidget);
    });

    testWidgets('enables save button when editing', (tester) async {
      final event = Event(
        id: 1,
        name: 'Montaje de escenario',
        location: 'Oviedo',
        type: EventType.setup,
        startDateTime: DateTime(2027, 1, 15, 9),
        durationMinutes: 480,
        status: EventStatus.inProgress,
        createdAt: DateTime(2027, 1, 1),
        updatedAt: DateTime(2027, 1, 1),
      );

      await pumpForm(tester, event: event);

      await tester.scrollUntilVisible(
        find.text('Guardar cambios'),
        200,
        scrollable: find.byType(Scrollable).first,
      );

      await tester.pumpAndSettle();

      final button = tester.widget<FilledButton>(
        find.widgetWithText(FilledButton, 'Guardar cambios'),
      );

      expect(button.onPressed, isNotNull);
      expect(find.text('Editar evento'), findsOneWidget);
    });
  });
}
