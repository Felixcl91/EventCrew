import 'package:drift/native.dart';
import 'package:eventcrew/core/database/app_database.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  late AppDatabase database;

  setUp(() {
    database = AppDatabase(NativeDatabase.memory());
  });

  tearDown(() async {
    await database.close();
  });

  Future<int> createWorker({String firstName = 'Marcos'}) {
    return database.workersDao.insertWorker(
      WorkersCompanion.insert(
        firstName: firstName,
        lastName: 'García López',
        phone: '600000001',
      ),
    );
  }

  Future<int> createEvent({String name = 'Nissan IFEMA Madrid'}) {
    return database
        .into(database.events)
        .insert(
          EventsCompanion.insert(
            name: name,
            location: 'IFEMA Madrid',
            type: 'setup',
            startDateTime: DateTime(2027, 1, 15, 8),
            durationMinutes: 360,
          ),
        );
  }

  Future<void> assignWorker({
    required int eventId,
    required int workerId,
  }) async {
    await database
        .into(database.eventWorkers)
        .insert(
          EventWorkersCompanion.insert(eventId: eventId, workerId: workerId),
        );
  }

  final foreignKeyViolation = throwsA(
    predicate<Object>(
      (error) => error.toString().contains('FOREIGN KEY constraint failed'),
    ),
  );

  group('EventWorkers table constraints', () {
    test('assigns a worker to an event', () async {
      final workerId = await createWorker();
      final eventId = await createEvent();

      await assignWorker(eventId: eventId, workerId: workerId);

      final assignment = await database
          .select(database.eventWorkers)
          .getSingle();

      expect(assignment.eventId, eventId);
      expect(assignment.workerId, workerId);
    });

    test('assigns multiple workers to one event', () async {
      final firstWorkerId = await createWorker();
      final secondWorkerId = await createWorker(firstName: 'Ana');

      final eventId = await createEvent();

      await assignWorker(eventId: eventId, workerId: firstWorkerId);

      await assignWorker(eventId: eventId, workerId: secondWorkerId);

      final assignments = await database.select(database.eventWorkers).get();

      expect(assignments, hasLength(2));

      expect(
        assignments.every((assignment) => assignment.eventId == eventId),
        isTrue,
      );

      expect(
        assignments.map((assignment) => assignment.workerId),
        unorderedEquals([firstWorkerId, secondWorkerId]),
      );
    });

    test('assigns one worker to multiple events', () async {
      final workerId = await createWorker();

      final firstEventId = await createEvent();

      final secondEventId = await createEvent(name: 'Congreso Madrid');

      await assignWorker(eventId: firstEventId, workerId: workerId);

      await assignWorker(eventId: secondEventId, workerId: workerId);

      final assignments = await database.select(database.eventWorkers).get();

      expect(assignments, hasLength(2));

      expect(
        assignments.every((assignment) => assignment.workerId == workerId),
        isTrue,
      );

      expect(
        assignments.map((assignment) => assignment.eventId),
        unorderedEquals([firstEventId, secondEventId]),
      );
    });

    test('rejects duplicate assignments', () async {
      final workerId = await createWorker();
      final eventId = await createEvent();

      await assignWorker(eventId: eventId, workerId: workerId);

      await expectLater(
        assignWorker(eventId: eventId, workerId: workerId),
        throwsA(
          predicate<Object>(
            (error) => error.toString().contains('UNIQUE constraint failed'),
          ),
        ),
      );

      final assignments = await database.select(database.eventWorkers).get();

      expect(assignments, hasLength(1));
    });

    test('rejects assignments to nonexistent events', () async {
      final workerId = await createWorker();

      await expectLater(
        assignWorker(eventId: 999, workerId: workerId),
        foreignKeyViolation,
      );

      expect(await database.select(database.eventWorkers).get(), isEmpty);
    });

    test('rejects assignments to nonexistent workers', () async {
      final eventId = await createEvent();

      await expectLater(
        assignWorker(eventId: eventId, workerId: 999),
        foreignKeyViolation,
      );

      expect(await database.select(database.eventWorkers).get(), isEmpty);
    });

    test('deletes only the assignments of a deleted event', () async {
      final firstWorkerId = await createWorker();

      final secondWorkerId = await createWorker(firstName: 'Ana');

      final firstEventId = await createEvent();

      final secondEventId = await createEvent(name: 'Congreso Madrid');

      await assignWorker(eventId: firstEventId, workerId: firstWorkerId);

      await assignWorker(eventId: firstEventId, workerId: secondWorkerId);

      await assignWorker(eventId: secondEventId, workerId: firstWorkerId);

      final deletedRows = await (database.delete(
        database.events,
      )..where((table) => table.id.equals(firstEventId))).go();

      final events = await database.select(database.events).get();

      final assignments = await database.select(database.eventWorkers).get();

      final workers = await database.workersDao.getAllWorkers();

      expect(deletedRows, 1);

      expect(events, hasLength(1));
      expect(events.single.id, secondEventId);

      expect(assignments, hasLength(1));
      expect(assignments.single.eventId, secondEventId);
      expect(assignments.single.workerId, firstWorkerId);

      expect(workers, hasLength(2));
    });

    test('prevents deletion of an assigned worker', () async {
      final workerId = await createWorker();
      final eventId = await createEvent();

      await assignWorker(eventId: eventId, workerId: workerId);

      await expectLater(
        database.workersDao.deleteWorker(workerId),
        foreignKeyViolation,
      );

      final workers = await database.workersDao.getAllWorkers();

      final events = await database.select(database.events).get();

      final assignments = await database.select(database.eventWorkers).get();

      expect(workers, hasLength(1));
      expect(workers.single.id, workerId);

      expect(events, hasLength(1));
      expect(events.single.id, eventId);

      expect(assignments, hasLength(1));
      expect(assignments.single.workerId, workerId);
      expect(assignments.single.eventId, eventId);
    });
  });
}
