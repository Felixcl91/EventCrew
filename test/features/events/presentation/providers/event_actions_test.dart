import 'package:drift/native.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:eventcrew/core/database/app_database.dart';
import 'package:eventcrew/core/database/database_provider.dart';
import 'package:eventcrew/features/events/domain/entities/event_input.dart';
import 'package:eventcrew/features/events/domain/enums/event_type.dart';
import 'package:eventcrew/features/events/presentation/providers/event_providers.dart';
import 'package:eventcrew/features/events/domain/enums/event_status.dart';

void main() {
  late AppDatabase database;
  late ProviderContainer container;
  late EventActions actions;

  setUp(() async {
    database = AppDatabase(NativeDatabase.memory());

    container = ProviderContainer(
      overrides: [appDatabaseProvider.overrideWithValue(database)],
    );

    await container.read(eventActionsProvider.future);

    actions = container.read(eventActionsProvider.notifier);
  });

  tearDown(() async {
    container.dispose();
    await database.close();
  });

  EventInput createInput({String name = 'Montaje de escenario'}) {
    return EventInput(
      name: name,
      location: 'Oviedo',
      type: EventType.setup,
      startDateTime: DateTime(2027, 1, 15, 9),
      durationMinutes: 120,
    );
  }

  Future<int> createWorker() {
    return database.workersDao.insertWorker(
      WorkersCompanion.insert(
        firstName: 'Ana',
        lastName: 'García',
        phone: '600123456',
      ),
    );
  }

  Future<int> createEventWithStatus(EventStatus status) {
    return container
        .read(eventRepositoryProvider)
        .createEvent(
          EventInput(
            name: 'Montaje de escenario',
            location: 'Oviedo',
            type: EventType.setup,
            startDateTime: DateTime(2027, 1, 15, 9),
            durationMinutes: 480,
            status: status,
          ),
          [],
        );
  }

  group('EventActions', () {
    test('initial state is AsyncData', () {
      final state = container.read(eventActionsProvider);

      expect(state.hasValue, isTrue);
      expect(state.isLoading, isFalse);
      expect(state.hasError, isFalse);
    });

    test('creates an event successfully', () async {
      await actions.createEvent(createInput(), []);

      final state = container.read(eventActionsProvider);
      final events = await database.eventsDao.getAllEvents();

      expect(state.hasError, isFalse);
      expect(state.isLoading, isFalse);
      expect(events, hasLength(1));
      expect(events.single.name, 'Montaje de escenario');
    });

    test('creates an event with assigned workers', () async {
      final workerId = await createWorker();

      await actions.createEvent(createInput(), [workerId]);

      final events = await database.eventsDao.getAllEvents();

      final workers = await database.eventsDao.getWorkersForEvent(
        events.single.id,
      );

      expect(container.read(eventActionsProvider).hasError, isFalse);

      expect(workers, hasLength(1));
      expect(workers.single.id, workerId);
    });

    test('handles creation errors and rolls back', () async {
      await actions.createEvent(createInput(), [999999]);

      final state = container.read(eventActionsProvider);
      final events = await database.eventsDao.getAllEvents();

      expect(state.hasError, isTrue);
      expect(state.isLoading, isFalse);
      expect(events, isEmpty);
    });

    test('updates an event successfully', () async {
      final repository = container.read(eventRepositoryProvider);

      final id = await repository.createEvent(createInput(), []);

      await actions.updateEvent(
        id,
        createInput(name: 'Evento actualizado'),
        [],
      );

      final event = await repository.getEventById(id);

      expect(container.read(eventActionsProvider).hasError, isFalse);

      expect(event!.name, 'Evento actualizado');
    });

    test('handles updating a nonexistent event', () async {
      await actions.updateEvent(999999, createInput(), []);

      final state = container.read(eventActionsProvider);

      expect(state.hasError, isTrue);
      expect(state.error, isA<StateError>());
    });

    test('deletes an event successfully', () async {
      final repository = container.read(eventRepositoryProvider);

      final id = await repository.createEvent(createInput(), []);

      await actions.deleteEvent(id);

      expect(container.read(eventActionsProvider).hasError, isFalse);

      expect(await repository.getEventById(id), isNull);
    });

    test('handles deleting a nonexistent event', () async {
      await actions.deleteEvent(999999);

      final state = container.read(eventActionsProvider);

      expect(state.hasError, isTrue);
      expect(state.error, isA<StateError>());
    });

    test('invalidates event detail after updating', () async {
      final repository = container.read(eventRepositoryProvider);

      final id = await repository.createEvent(createInput(), []);

      final provider = eventDetailProvider(id);

      final subscription = container.listen(provider, (_, _) {});

      addTearDown(subscription.close);

      final original = await container.read(provider.future);

      expect(original!.event.name, 'Montaje de escenario');

      await actions.updateEvent(
        id,
        createInput(name: 'Evento actualizado'),
        [],
      );

      final updated = await container.read(provider.future);

      expect(updated!.event.name, 'Evento actualizado');
    });

    test('invalidates event detail after deleting', () async {
      final repository = container.read(eventRepositoryProvider);

      final id = await repository.createEvent(createInput(), []);

      final provider = eventDetailProvider(id);

      final subscription = container.listen(provider, (_, _) {});

      addTearDown(subscription.close);

      expect(await container.read(provider.future), isNotNull);

      await actions.deleteEvent(id);

      expect(await container.read(provider.future), isNull);
    });

    test('ignores another operation while loading', () async {
      final firstOperation = actions.createEvent(
        createInput(name: 'Primer evento'),
        [],
      );

      expect(container.read(eventActionsProvider).isLoading, isTrue);

      await actions.createEvent(createInput(name: 'Segundo evento'), []);

      await firstOperation;

      final events = await database.eventsDao.getAllEvents();

      expect(events, hasLength(1));
      expect(events.single.name, 'Primer evento');
    });

    test('recovers after a failed operation', () async {
      await actions.deleteEvent(999999);

      expect(container.read(eventActionsProvider).hasError, isTrue);

      await actions.createEvent(createInput(), []);

      final state = container.read(eventActionsProvider);
      final events = await database.eventsDao.getAllEvents();

      expect(state.hasError, isFalse);
      expect(state.isLoading, isFalse);
      expect(events, hasLength(1));
    });
    test('changes pending event to in progress', () async {
      final repository = container.read(eventRepositoryProvider);

      final id = await repository.createEvent(
        EventInput(
          name: 'Montaje de escenario',
          location: 'Oviedo',
          type: EventType.setup,
          startDateTime: DateTime(2027, 1, 15, 9),
          durationMinutes: 480,
        ),
        [],
      );

      await container
          .read(eventActionsProvider.notifier)
          .changeEventStatus(id, EventStatus.inProgress);

      final event = await repository.getEventById(id);

      expect(event!.status, EventStatus.inProgress);
      expect(container.read(eventActionsProvider).hasError, isFalse);
    });
    test('changes in progress event to completed', () async {
      final id = await createEventWithStatus(EventStatus.inProgress);

      await container
          .read(eventActionsProvider.notifier)
          .changeEventStatus(id, EventStatus.completed);

      final event = await container
          .read(eventRepositoryProvider)
          .getEventById(id);

      expect(event!.status, EventStatus.completed);
      expect(container.read(eventActionsProvider).hasError, isFalse);
    });
    test('cancels pending event', () async {
      final id = await createEventWithStatus(EventStatus.pending);

      await container
          .read(eventActionsProvider.notifier)
          .changeEventStatus(id, EventStatus.cancelled);

      final event = await container
          .read(eventRepositoryProvider)
          .getEventById(id);

      expect(event!.status, EventStatus.cancelled);
      expect(container.read(eventActionsProvider).hasError, isFalse);
    });
    test('cancels in progress event', () async {
      final id = await createEventWithStatus(EventStatus.inProgress);

      await container
          .read(eventActionsProvider.notifier)
          .changeEventStatus(id, EventStatus.cancelled);

      final event = await container
          .read(eventRepositoryProvider)
          .getEventById(id);

      expect(event!.status, EventStatus.cancelled);
      expect(container.read(eventActionsProvider).hasError, isFalse);
    });
    test('rejects pending to completed transition', () async {
      final id = await createEventWithStatus(EventStatus.pending);

      await container
          .read(eventActionsProvider.notifier)
          .changeEventStatus(id, EventStatus.completed);

      final event = await container
          .read(eventRepositoryProvider)
          .getEventById(id);

      expect(event!.status, EventStatus.pending);
      expect(container.read(eventActionsProvider).hasError, isTrue);
    });
    test('rejects reopening completed event', () async {
      final id = await createEventWithStatus(EventStatus.completed);

      await container
          .read(eventActionsProvider.notifier)
          .changeEventStatus(id, EventStatus.inProgress);

      final event = await container
          .read(eventRepositoryProvider)
          .getEventById(id);

      expect(event!.status, EventStatus.completed);
      expect(container.read(eventActionsProvider).hasError, isTrue);
    });
    test('rejects reopening cancelled event', () async {
      final id = await createEventWithStatus(EventStatus.cancelled);

      await container
          .read(eventActionsProvider.notifier)
          .changeEventStatus(id, EventStatus.pending);

      final event = await container
          .read(eventRepositoryProvider)
          .getEventById(id);

      expect(event!.status, EventStatus.cancelled);
      expect(container.read(eventActionsProvider).hasError, isTrue);
    });

    test('preserves event data and workers when changing status', () async {
      final repository = container.read(eventRepositoryProvider);

      final workerId = await database.workersDao.insertWorker(
        WorkersCompanion.insert(
          firstName: 'Juan',
          lastName: 'García',
          phone: '600123456',
        ),
      );

      final id = await repository.createEvent(
        EventInput(
          name: 'Montaje de iluminación',
          client: 'Producciones Asturias',
          location: 'Gijón',
          type: EventType.setup,
          startDateTime: DateTime(2027, 1, 20, 8),
          durationMinutes: 480,
          status: EventStatus.pending,
          contactName: 'Carlos García',
          contactPhone: '600123456',
          notes: 'Revisar el material',
        ),
        [workerId],
      );

      final before = (await repository.getEventWithWorkers(id))!;

      await container
          .read(eventActionsProvider.notifier)
          .changeEventStatus(id, EventStatus.inProgress);

      final after = (await repository.getEventWithWorkers(id))!;

      expect(container.read(eventActionsProvider).hasError, isFalse);

      expect(after.event.status, EventStatus.inProgress);
      expect(after.event.id, before.event.id);
      expect(after.event.name, before.event.name);
      expect(after.event.client, before.event.client);
      expect(after.event.location, before.event.location);
      expect(after.event.type, before.event.type);
      expect(after.event.startDateTime, before.event.startDateTime);
      expect(after.event.durationMinutes, before.event.durationMinutes);
      expect(after.event.endDateTime, before.event.endDateTime);
      expect(after.event.contactName, before.event.contactName);
      expect(after.event.contactPhone, before.event.contactPhone);
      expect(after.event.notes, before.event.notes);
      expect(after.event.createdAt, before.event.createdAt);

      expect(after.workers.length, 1);
      expect(after.workers.single.id, workerId);
    });
  });
}
