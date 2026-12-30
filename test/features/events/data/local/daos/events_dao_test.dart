import 'package:drift/native.dart';
import 'package:eventcrew/core/database/app_database.dart';
import 'package:eventcrew/features/events/data/local/daos/events_dao.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:drift/drift.dart' show Value;

void main() {
  late AppDatabase database;
  late EventsDao dao;

  setUp(() {
    database = AppDatabase(NativeDatabase.memory());
    dao = database.eventsDao;
  });

  tearDown(() async {
    await database.close();
  });

  EventsCompanion createEvent({
    String name = 'Montaje de escenario',
    DateTime? startDateTime,
  }) {
    return EventsCompanion.insert(
      name: name,
      location: 'Oviedo',
      type: 'setup',
      startDateTime: startDateTime ?? DateTime(2027, 1, 15, 9),
      durationMinutes: 120,
    );
  }

  Future<int> createWorker({
    String firstName = 'Juan',
    String lastName = 'García',
  }) {
    return database.workersDao.insertWorker(
      WorkersCompanion.insert(
        firstName: firstName,
        lastName: lastName,
        phone: '600123456',
      ),
    );
  }

  group('EventsDao - CRUD', () {
    test('inserts and retrieves an event', () async {
      final id = await dao.insertEvent(createEvent());

      final event = await dao.getEventById(id);

      expect(event, isNotNull);
      expect(event!.id, id);
      expect(event.name, 'Montaje de escenario');
      expect(event.location, 'Oviedo');
      expect(event.type, 'setup');
      expect(event.durationMinutes, 120);
      expect(event.status, 'pending');
    });

    test('returns events ordered by date and id', () async {
      final firstId = await dao.insertEvent(
        createEvent(
          name: 'Evento posterior',
          startDateTime: DateTime(2027, 1, 20),
        ),
      );

      final secondId = await dao.insertEvent(
        createEvent(
          name: 'Evento anterior',
          startDateTime: DateTime(2027, 1, 10),
        ),
      );

      final thirdId = await dao.insertEvent(
        createEvent(
          name: 'Evento misma fecha',
          startDateTime: DateTime(2027, 1, 10),
        ),
      );

      final events = await dao.getAllEvents();

      expect(events.map((event) => event.id).toList(), [
        secondId,
        thirdId,
        firstId,
      ]);
    });

    test('returns null for a nonexistent event', () async {
      final event = await dao.getEventById(999);

      expect(event, isNull);
    });

    test('updates an existing event', () async {
      final id = await dao.insertEvent(createEvent());
      final original = (await dao.getEventById(id))!;

      final result = await dao.updateEvent(
        original.copyWith(
          name: 'Montaje actualizado',
          durationMinutes: 180,
          status: 'inProgress',
        ),
      );

      final updated = (await dao.getEventById(id))!;

      expect(result, isTrue);
      expect(updated.name, 'Montaje actualizado');
      expect(updated.durationMinutes, 180);
      expect(updated.status, 'inProgress');
      expect(updated.createdAt, original.createdAt);
    });

    test('deletes an existing event', () async {
      final id = await dao.insertEvent(createEvent());

      final deleted = await dao.deleteEvent(id);

      expect(deleted, 1);
      expect(await dao.getEventById(id), isNull);
      expect(await dao.getAllEvents(), isEmpty);
    });

    test('watchAllEvents emits changes', () async {
      final expectation = expectLater(
        dao.watchAllEvents(),
        emitsInOrder([isEmpty, hasLength(1)]),
      );

      await dao.watchAllEvents().first;

      await dao.insertEvent(createEvent());

      await expectation;
    });
  });

  group('EventsDao - Assignments', () {
    test('assigns a worker to an event', () async {
      final eventId = await dao.insertEvent(createEvent());
      final workerId = await createWorker();

      await dao.assignWorkerToEvent(eventId, workerId);

      final workers = await dao.getWorkersForEvent(eventId);

      expect(workers, hasLength(1));
      expect(workers.single.id, workerId);
    });

    test('returns assigned workers ordered by name', () async {
      final eventId = await dao.insertEvent(createEvent());

      final worker1 = await createWorker(firstName: 'Pedro');
      final worker2 = await createWorker(firstName: 'Ana');
      final worker3 = await createWorker(firstName: 'Carlos');

      final unassignedWorker = await createWorker(firstName: 'David');

      await dao.assignWorkerToEvent(eventId, worker1);
      await dao.assignWorkerToEvent(eventId, worker2);
      await dao.assignWorkerToEvent(eventId, worker3);

      final workers = await dao.getWorkersForEvent(eventId);
      final ids = workers.map((worker) => worker.id).toList();

      expect(ids, [worker2, worker3, worker1]);
      expect(ids, isNot(contains(unassignedWorker)));
    });

    test('watchWorkersForEvent emits assignment changes', () async {
      final eventId = await dao.insertEvent(createEvent());
      final workerId = await createWorker();

      final expectation = expectLater(
        dao.watchWorkersForEvent(eventId),
        emitsInOrder([isEmpty, hasLength(1)]),
      );

      await dao.watchWorkersForEvent(eventId).first;

      await dao.assignWorkerToEvent(eventId, workerId);

      await expectation;
    });

    test('removes a worker assignment', () async {
      final eventId = await dao.insertEvent(createEvent());
      final workerId = await createWorker();

      await dao.assignWorkerToEvent(eventId, workerId);

      final removed = await dao.removeWorkerFromEvent(eventId, workerId);

      expect(removed, 1);
      expect(await dao.getWorkersForEvent(eventId), isEmpty);
      expect(await dao.getEventById(eventId), isNotNull);
      expect(await database.workersDao.getWorkerById(workerId), isNotNull);
    });

    test('removes all worker assignments from an event', () async {
      final eventId = await dao.insertEvent(createEvent());
      final otherEventId = await dao.insertEvent(createEvent());

      final worker1 = await createWorker(firstName: 'Juan');
      final worker2 = await createWorker(firstName: 'Pedro');

      await dao.assignWorkerToEvent(eventId, worker1);
      await dao.assignWorkerToEvent(eventId, worker2);
      await dao.assignWorkerToEvent(otherEventId, worker1);

      final removed = await dao.removeAllWorkersFromEvent(eventId);

      expect(removed, 2);
      expect(await dao.getWorkersForEvent(eventId), isEmpty);
      expect(await dao.getWorkersForEvent(otherEventId), hasLength(1));
      expect(await database.workersDao.getAllWorkers(), hasLength(2));
    });

    test('preserves assigned workers when they become inactive', () async {
      final eventId = await dao.insertEvent(createEvent());
      final workerId = await createWorker();

      await dao.assignWorkerToEvent(eventId, workerId);

      final worker = (await database.workersDao.getWorkerById(workerId))!;

      await database.workersDao.updateWorker(worker.copyWith(isActive: false));

      final workers = await dao.getWorkersForEvent(eventId);

      expect(workers, hasLength(1));
      expect(workers.single.id, workerId);
      expect(workers.single.isActive, isFalse);
    });
  });

  group('EventsDao - Transactions', () {
    test('creates an event with assigned workers', () async {
      final worker1 = await createWorker(firstName: 'Ana');
      final worker2 = await createWorker(firstName: 'Pedro');

      final eventId = await dao.insertEventWithWorkers(createEvent(), [
        worker1,
        worker2,
      ]);

      final event = await dao.getEventById(eventId);
      final workers = await dao.getWorkersForEvent(eventId);

      expect(event, isNotNull);
      expect(workers, hasLength(2));
      expect(workers.map((worker) => worker.id).toList(), [worker1, worker2]);
    });

    test('creates an event without assigned workers', () async {
      final eventId = await dao.insertEventWithWorkers(createEvent(), []);

      expect(await dao.getEventById(eventId), isNotNull);
      expect(await dao.getWorkersForEvent(eventId), isEmpty);
    });

    test('updates an event and replaces its assignments', () async {
      final worker1 = await createWorker(firstName: 'Ana');
      final worker2 = await createWorker(firstName: 'Pedro');
      final worker3 = await createWorker(firstName: 'Carlos');

      final eventId = await dao.insertEventWithWorkers(createEvent(), [
        worker1,
        worker2,
      ]);

      final original = (await dao.getEventById(eventId))!;

      final result = await dao.updateEventWithWorkers(
        original.copyWith(name: 'Evento actualizado', durationMinutes: 180),
        [worker2, worker3],
      );

      final updated = (await dao.getEventById(eventId))!;
      final workers = await dao.getWorkersForEvent(eventId);

      expect(result, isTrue);
      expect(updated.name, 'Evento actualizado');
      expect(updated.durationMinutes, 180);
      expect(workers.map((worker) => worker.id).toList(), [worker3, worker2]);
      expect(await database.workersDao.getAllWorkers(), hasLength(3));
    });

    test('rolls back event creation when an assignment fails', () async {
      final workerId = await createWorker();

      await expectLater(
        dao.insertEventWithWorkers(createEvent(), [workerId, 999999]),
        throwsA(
          isA<StateError>().having(
            (error) => error.message,
            'message',
            'Worker 999999 not found',
          ),
        ),
      );

      expect(await dao.getAllEvents(), isEmpty);
      expect(await database.select(database.eventWorkers).get(), isEmpty);
      expect(await database.workersDao.getWorkerById(workerId), isNotNull);
    });

    test('rolls back event update when an assignment fails', () async {
      final worker1 = await createWorker(firstName: 'Ana');
      final worker2 = await createWorker(firstName: 'Pedro');

      final eventId = await dao.insertEventWithWorkers(createEvent(), [
        worker1,
      ]);

      final original = (await dao.getEventById(eventId))!;

      await expectLater(
        dao.updateEventWithWorkers(
          original.copyWith(name: 'Cambio no válido', durationMinutes: 240),
          [worker2, 999999],
        ),
        throwsA(
          isA<StateError>().having(
            (error) => error.message,
            'message',
            'Worker 999999 not found',
          ),
        ),
      );

      final restored = (await dao.getEventById(eventId))!;
      final workers = await dao.getWorkersForEvent(eventId);

      expect(restored, original);
      expect(workers, hasLength(1));
      expect(workers.single.id, worker1);
    });

    test('returns false when updating a nonexistent event', () async {
      final eventId = await dao.insertEvent(createEvent());
      final workerId = await createWorker();

      final original = (await dao.getEventById(eventId))!;

      final result = await dao.updateEventWithWorkers(
        original.copyWith(id: 999999),
        [workerId],
      );

      expect(result, isFalse);
      expect(await dao.getAllEvents(), hasLength(1));
      expect(await dao.getEventById(eventId), original);
      expect(await database.select(database.eventWorkers).get(), isEmpty);
    });

    test(
      'rolls back event creation after partial assignment failure',
      () async {
        final worker1 = await createWorker(firstName: 'Juan');

        final worker2 = await createWorker(firstName: 'Pedro');

        await database.customStatement('''
    CREATE TEMP TRIGGER fail_worker_assignment
    BEFORE INSERT ON event_workers
    WHEN NEW.worker_id = $worker2
    BEGIN
      SELECT RAISE(ABORT, 'Forced assignment failure');
    END;
  ''');

        await expectLater(
          dao.insertEventWithWorkers(createEvent(), [worker1, worker2]),
          throwsA(
            predicate(
              (error) => error.toString().contains('Forced assignment failure'),
            ),
          ),
        );

        final events = await dao.getAllEvents();

        expect(events, isEmpty);

        final assignments = await database.select(database.eventWorkers).get();

        expect(assignments, isEmpty);

        final workers = await database.workersDao.getAllWorkers();

        expect(workers.length, 2);
      },
    );

    test('rolls back event update after partial assignment failure', () async {
      final worker1 = await createWorker(firstName: 'Juan');

      final worker2 = await createWorker(firstName: 'Pedro');

      final worker3 = await createWorker(firstName: 'Carlos');

      final eventId = await dao.insertEventWithWorkers(
        createEvent(name: 'Evento original'),
        [worker1],
      );

      final original = (await dao.getEventById(eventId))!;

      await database.customStatement('''
    CREATE TEMP TRIGGER fail_worker_assignment
    BEFORE INSERT ON event_workers
    WHEN NEW.worker_id = $worker3
    BEGIN
      SELECT RAISE(ABORT, 'Forced assignment failure');
    END;
  ''');

      await expectLater(
        dao.updateEventWithWorkers(
          original.copyWith(name: 'Evento modificado'),
          [worker2, worker3],
        ),
        throwsA(
          predicate(
            (error) => error.toString().contains('Forced assignment failure'),
          ),
        ),
      );

      final event = await dao.getEventById(eventId);
      final workers = await dao.getWorkersForEvent(eventId);

      expect(event, original);
      expect(workers.length, 1);
      expect(workers.single.id, worker1);
    });
  });

  group('EventsDao - Assignment validation', () {
    Future<int> createInactiveWorker() {
      return database.workersDao.insertWorker(
        WorkersCompanion.insert(
          firstName: 'Pedro',
          lastName: 'López',
          phone: '600123456',
          isActive: const Value(false),
        ),
      );
    }

    test('rejects inactive workers when creating an event', () async {
      final workerId = await createInactiveWorker();

      await expectLater(
        dao.insertEventWithWorkers(createEvent(), [workerId]),
        throwsA(isA<StateError>()),
      );

      expect(await dao.getAllEvents(), isEmpty);
    });

    test('rejects duplicate worker assignments on creation', () async {
      final workerId = await createWorker();

      await expectLater(
        dao.insertEventWithWorkers(createEvent(), [workerId, workerId]),
        throwsA(isA<ArgumentError>()),
      );

      expect(await dao.getAllEvents(), isEmpty);
    });

    test('rejects new inactive workers on update', () async {
      final activeId = await createWorker();
      final inactiveId = await createInactiveWorker();

      final eventId = await dao.insertEventWithWorkers(createEvent(), [
        activeId,
      ]);

      final event = (await dao.getEventById(eventId))!;

      await expectLater(
        dao.updateEventWithWorkers(event.copyWith(name: 'Evento modificado'), [
          activeId,
          inactiveId,
        ]),
        throwsA(isA<StateError>()),
      );

      expect(await dao.getEventById(eventId), event);

      final workers = await dao.getWorkersForEvent(eventId);

      expect(workers.map((worker) => worker.id), [activeId]);
    });

    test('preserves existing inactive worker assignments', () async {
      final workerId = await createWorker();

      final eventId = await dao.insertEventWithWorkers(createEvent(), [
        workerId,
      ]);

      final worker = (await database.workersDao.getWorkerById(workerId))!;

      await database.workersDao.updateWorker(worker.copyWith(isActive: false));

      final event = (await dao.getEventById(eventId))!;

      final updated = await dao.updateEventWithWorkers(
        event.copyWith(name: 'Evento modificado'),
        [workerId],
      );

      expect(updated, isTrue);

      final workers = await dao.getWorkersForEvent(eventId);

      expect(workers, hasLength(1));
      expect(workers.single.id, workerId);
      expect(workers.single.isActive, isFalse);
    });

    test('allows removing an existing inactive worker', () async {
      final workerId = await createWorker();

      final eventId = await dao.insertEventWithWorkers(createEvent(), [
        workerId,
      ]);

      final worker = (await database.workersDao.getWorkerById(workerId))!;

      await database.workersDao.updateWorker(worker.copyWith(isActive: false));

      final event = (await dao.getEventById(eventId))!;

      final updated = await dao.updateEventWithWorkers(event, []);

      expect(updated, isTrue);
      expect(await dao.getWorkersForEvent(eventId), isEmpty);

      expect(await database.workersDao.getWorkerById(workerId), isNotNull);
    });

    test('rejects duplicate worker assignments on update', () async {
      final workerId = await createWorker();

      final eventId = await dao.insertEventWithWorkers(createEvent(), [
        workerId,
      ]);

      final event = (await dao.getEventById(eventId))!;

      await expectLater(
        dao.updateEventWithWorkers(event, [workerId, workerId]),
        throwsA(isA<ArgumentError>()),
      );

      final workers = await dao.getWorkersForEvent(eventId);

      expect(workers, hasLength(1));
      expect(workers.single.id, workerId);
    });

    test('rejects direct assignment of an inactive worker', () async {
      final workerId = await createInactiveWorker();
      final eventId = await dao.insertEvent(createEvent());

      await expectLater(
        dao.assignWorkerToEvent(eventId, workerId),
        throwsA(isA<StateError>()),
      );

      expect(await dao.getWorkersForEvent(eventId), isEmpty);
    });

    test('rejects direct assignment of a missing worker', () async {
      final eventId = await dao.insertEvent(createEvent());

      await expectLater(
        dao.assignWorkerToEvent(eventId, 999999),
        throwsA(isA<StateError>()),
      );

      expect(await dao.getWorkersForEvent(eventId), isEmpty);
    });

    test('allows direct assignment of an active worker', () async {
      final workerId = await createWorker();
      final eventId = await dao.insertEvent(createEvent());

      await dao.assignWorkerToEvent(eventId, workerId);

      final workers = await dao.getWorkersForEvent(eventId);

      expect(workers, hasLength(1));
      expect(workers.single.id, workerId);
    });

    test('rejects reassignment of a removed inactive worker', () async {
      final workerId = await createWorker();

      final eventId = await dao.insertEventWithWorkers(createEvent(), [
        workerId,
      ]);

      final worker = (await database.workersDao.getWorkerById(workerId))!;

      await database.workersDao.updateWorker(worker.copyWith(isActive: false));

      await dao.removeWorkerFromEvent(eventId, workerId);

      await expectLater(
        dao.assignWorkerToEvent(eventId, workerId),
        throwsA(isA<StateError>()),
      );

      expect(await dao.getWorkersForEvent(eventId), isEmpty);
    });
  });
}
