import 'package:drift/drift.dart';
import 'package:drift_flutter/drift_flutter.dart';
import 'package:eventcrew/features/workers/data/local/tables/workers_table.dart';
import 'package:eventcrew/features/workers/data/local/daos/workers_dao.dart';
import 'package:eventcrew/features/events/data/local/tables/events_table.dart';
import 'package:eventcrew/features/events/data/local/tables/event_workers_table.dart';
import 'package:eventcrew/features/events/data/local/daos/events_dao.dart';

part 'app_database.g.dart';

@DriftDatabase(
  tables: [Workers, Events, EventWorkers],
  daos: [WorkersDao, EventsDao],
)
class AppDatabase extends _$AppDatabase {
  AppDatabase([QueryExecutor? executor])
    : super(executor ?? driftDatabase(name: 'eventcrew'));

  @override
  int get schemaVersion => 2;

  @override
  MigrationStrategy get migration => MigrationStrategy(
    onCreate: (Migrator m) async {
      await m.createAll();
    },
    onUpgrade: (Migrator m, int from, int to) async {
      await transaction(() async {
        if (from < 2) {
          await m.createTable(events);
          await m.createTable(eventWorkers);
        }
      });
    },
    beforeOpen: (OpeningDetails details) async {
      await customStatement('PRAGMA foreign_keys = ON');
    },
  );
}
