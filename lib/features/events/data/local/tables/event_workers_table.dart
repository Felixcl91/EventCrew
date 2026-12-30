import 'package:drift/drift.dart';
import 'package:eventcrew/features/events/data/local/tables/events_table.dart';
import 'package:eventcrew/features/workers/data/local/tables/workers_table.dart';

@DataClassName('EventWorkerData')
class EventWorkers extends Table {
  IntColumn get eventId =>
      integer().references(Events, #id, onDelete: KeyAction.cascade)();

  IntColumn get workerId =>
      integer().references(Workers, #id, onDelete: KeyAction.restrict)();

  @override
  Set<Column> get primaryKey => {eventId, workerId};
}
