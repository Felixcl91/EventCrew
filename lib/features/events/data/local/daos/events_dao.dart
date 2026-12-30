import 'package:drift/drift.dart';
import 'package:eventcrew/core/database/app_database.dart';
import 'package:eventcrew/features/events/data/local/tables/events_table.dart';
import 'package:eventcrew/features/events/data/local/tables/event_workers_table.dart';
import 'package:eventcrew/features/workers/data/local/tables/workers_table.dart';

part 'events_dao.g.dart';

@DriftAccessor(tables: [Events, EventWorkers, Workers])
class EventsDao extends DatabaseAccessor<AppDatabase> with _$EventsDaoMixin {
  EventsDao(super.db);

  Future<List<EventData>> getAllEvents() {
    return (select(events)..orderBy([
          (table) => OrderingTerm.asc(table.startDateTime),
          (table) => OrderingTerm.asc(table.id),
        ]))
        .get();
  }

  Stream<List<EventData>> watchAllEvents() {
    return (select(events)..orderBy([
          (table) => OrderingTerm.asc(table.startDateTime),
          (table) => OrderingTerm.asc(table.id),
        ]))
        .watch();
  }

  Future<EventData?> getEventById(int id) {
    return (select(
      events,
    )..where((table) => table.id.equals(id))).getSingleOrNull();
  }

  Future<int> insertEvent(EventsCompanion event) {
    return into(events).insert(event);
  }

  Future<bool> updateEvent(EventData event) {
    return update(events).replace(event.copyWith(updatedAt: DateTime.now()));
  }

  Future<int> deleteEvent(int id) {
    return (delete(events)..where((table) => table.id.equals(id))).go();
  }

  Future<List<WorkerData>> getWorkersForEvent(int eventId) async {
    final query =
        select(workers).join([
            innerJoin(
              eventWorkers,
              eventWorkers.workerId.equalsExp(workers.id),
            ),
          ])
          ..where(eventWorkers.eventId.equals(eventId))
          ..orderBy([
            OrderingTerm.asc(workers.firstName),
            OrderingTerm.asc(workers.lastName),
            OrderingTerm.asc(workers.id),
          ]);

    final rows = await query.get();

    return rows.map((row) => row.readTable(workers)).toList();
  }

  Stream<List<WorkerData>> watchWorkersForEvent(int eventId) {
    final query =
        select(workers).join([
            innerJoin(
              eventWorkers,
              eventWorkers.workerId.equalsExp(workers.id),
            ),
          ])
          ..where(eventWorkers.eventId.equals(eventId))
          ..orderBy([
            OrderingTerm.asc(workers.firstName),
            OrderingTerm.asc(workers.lastName),
            OrderingTerm.asc(workers.id),
          ]);

    return query.watch().map(
      (rows) => rows.map((row) => row.readTable(workers)).toList(),
    );
  }

  Future<void> assignWorkerToEvent(int eventId, int workerId) {
    return transaction(() async {
      await _validateWorkerAssignments([workerId]);

      await _insertWorkerAssignment(eventId, workerId);
    });
  }

  Future<void> _insertWorkerAssignment(int eventId, int workerId) async {
    await into(eventWorkers).insert(
      EventWorkersCompanion.insert(eventId: eventId, workerId: workerId),
    );
  }

  Future<int> removeWorkerFromEvent(int eventId, int workerId) {
    return (delete(eventWorkers)..where(
          (table) =>
              table.eventId.equals(eventId) & table.workerId.equals(workerId),
        ))
        .go();
  }

  Future<int> removeAllWorkersFromEvent(int eventId) {
    return (delete(
      eventWorkers,
    )..where((table) => table.eventId.equals(eventId))).go();
  }

  Future<int> insertEventWithWorkers(
    EventsCompanion event,
    List<int> workerIds,
  ) {
    return transaction(() async {
      await _validateWorkerAssignments(workerIds);

      final eventId = await insertEvent(event);

      for (final workerId in workerIds) {
        await _insertWorkerAssignment(eventId, workerId);
      }

      return eventId;
    });
  }

  Future<bool> updateEventWithWorkers(EventData event, List<int> workerIds) {
    return transaction(() async {
      final existingEvent = await getEventById(event.id);

      if (existingEvent == null) {
        return false;
      }

      final existingWorkers = await getWorkersForEvent(event.id);

      final existingWorkerIds = existingWorkers
          .map((worker) => worker.id)
          .toSet();

      await _validateWorkerAssignments(
        workerIds,
        existingWorkerIds: existingWorkerIds,
      );

      final updated = await updateEvent(event);

      if (!updated) return false;

      await removeAllWorkersFromEvent(event.id);

      for (final workerId in workerIds) {
        await _insertWorkerAssignment(event.id, workerId);
      }

      return true;
    });
  }

  Future<void> _validateWorkerAssignments(
    List<int> workerIds, {
    Set<int> existingWorkerIds = const <int>{},
  }) async {
    if (workerIds.length != workerIds.toSet().length) {
      throw ArgumentError('Duplicate worker assignments are not allowed');
    }

    for (final workerId in workerIds) {
      if (existingWorkerIds.contains(workerId)) {
        continue;
      }

      final worker = await (select(
        workers,
      )..where((table) => table.id.equals(workerId))).getSingleOrNull();

      if (worker == null) {
        throw StateError('Worker $workerId not found');
      }

      if (!worker.isActive) {
        throw StateError('Worker $workerId is inactive');
      }
    }
  }
}
