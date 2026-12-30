import 'package:drift/native.dart';
import 'package:eventcrew/core/database/app_database.dart';
import 'package:eventcrew/features/events/data/repositories/event_repository_impl.dart';
import 'package:eventcrew/features/events/domain/entities/event_input.dart';
import 'package:eventcrew/features/events/domain/enums/event_status.dart';
import 'package:eventcrew/features/events/domain/enums/event_type.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  late AppDatabase database;
  late EventRepositoryImpl repository;

  setUp(() {
    database = AppDatabase(NativeDatabase.memory());
    repository = EventRepositoryImpl(database.eventsDao);
  });

  tearDown(() async {
    await database.close();
  });

  EventInput createInput({
    String name = 'Montaje de escenario',
    EventType type = EventType.setup,
    EventStatus status = EventStatus.pending,
    String? client,
    String? notes,
  }) {
    return EventInput(
      name: name,
      client: client,
      location: 'Oviedo',
      type: type,
      startDateTime: DateTime(2027, 1, 15, 9),
      durationMinutes: 120,
      status: status,
      notes: notes,
    );
  }

  Future<int> createWorker({String firstName = 'Juan'}) {
    return database.workersDao.insertWorker(
      WorkersCompanion.insert(
        firstName: firstName,
        lastName: 'García',
        phone: '600123456',
      ),
    );
  }

  group('EventRepositoryImpl', () {
    test('creates and retrieves an event', () async {
      final id = await repository.createEvent(
        createInput(client: 'Empresa de eventos', notes: 'Montaje exterior'),
        [],
      );

      final event = await repository.getEventById(id);

      expect(event, isNotNull);
      expect(event!.id, id);
      expect(event.name, 'Montaje de escenario');
      expect(event.client, 'Empresa de eventos');
      expect(event.location, 'Oviedo');
      expect(event.type, EventType.setup);
      expect(event.status, EventStatus.pending);
      expect(event.durationMinutes, 120);
      expect(event.notes, 'Montaje exterior');
      expect(event.endDateTime, DateTime(2027, 1, 15, 11));
    });

    test('returns all events', () async {
      await repository.createEvent(createInput(name: 'Evento 1'), []);

      await repository.createEvent(createInput(name: 'Evento 2'), []);

      final events = await repository.getAllEvents();

      expect(events, hasLength(2));
      expect(events.first.name, 'Evento 1');
      expect(events.last.name, 'Evento 2');
    });

    test('watchAllEvents emits changes', () async {
      final expectation = expectLater(
        repository.watchAllEvents(),
        emitsInOrder([isEmpty, hasLength(1)]),
      );

      await repository.watchAllEvents().first;

      await repository.createEvent(createInput(), []);

      await expectation;
    });

    test('returns null for a nonexistent event', () async {
      expect(await repository.getEventById(999999), isNull);

      expect(await repository.getEventWithWorkers(999999), isNull);
    });

    test('creates an event with assigned workers', () async {
      final worker1 = await createWorker(firstName: 'Ana');
      final worker2 = await createWorker(firstName: 'Pedro');

      final id = await repository.createEvent(createInput(), [
        worker1,
        worker2,
      ]);

      final result = await repository.getEventWithWorkers(id);

      expect(result, isNotNull);
      expect(result!.event.id, id);
      expect(result.workerCount, 2);
      expect(result.hasWorkers, isTrue);
      expect(result.workers.first.fullName, 'Ana García');
      expect(result.workers.map((worker) => worker.id).toList(), [
        worker1,
        worker2,
      ]);
      expect(() => result.workers.clear(), throwsUnsupportedError);
    });

    test('retrieves an event without workers', () async {
      final id = await repository.createEvent(createInput(), []);

      final result = await repository.getEventWithWorkers(id);

      expect(result, isNotNull);
      expect(result!.workers, isEmpty);
      expect(result.workerCount, 0);
      expect(result.hasWorkers, isFalse);
    });

    test('updates an event and its assignments', () async {
      final worker1 = await createWorker(firstName: 'Ana');
      final worker2 = await createWorker(firstName: 'Pedro');

      final id = await repository.createEvent(
        createInput(client: 'Cliente original', notes: 'Notas originales'),
        [worker1],
      );

      final original = (await repository.getEventById(id))!;

      final updated = await repository.updateEvent(
        id,
        createInput(
          name: 'Evento actualizado',
          type: EventType.teardown,
          status: EventStatus.inProgress,
        ),
        [worker2],
      );

      final result = (await repository.getEventWithWorkers(id))!;

      expect(updated, isTrue);
      expect(result.event.name, 'Evento actualizado');
      expect(result.event.type, EventType.teardown);
      expect(result.event.status, EventStatus.inProgress);
      expect(result.event.createdAt, original.createdAt);
      expect(result.event.client, isNull);
      expect(result.event.notes, isNull);
      expect(result.workers, hasLength(1));
      expect(result.workers.single.id, worker2);
    });

    test('returns false when updating a nonexistent event', () async {
      final result = await repository.updateEvent(999999, createInput(), []);

      expect(result, isFalse);
    });

    test('deletes an event without deleting its workers', () async {
      final workerId = await createWorker();

      final id = await repository.createEvent(createInput(), [workerId]);

      final deleted = await repository.deleteEvent(id);

      expect(deleted, isTrue);
      expect(await repository.getEventById(id), isNull);
      expect(await repository.getEventWithWorkers(id), isNull);
      expect(await database.eventsDao.getWorkersForEvent(id), isEmpty);
      expect(await database.workersDao.getWorkerById(workerId), isNotNull);
    });

    test('returns false when deleting a nonexistent event', () async {
      final result = await repository.deleteEvent(999999);

      expect(result, isFalse);
    });
  });
}
