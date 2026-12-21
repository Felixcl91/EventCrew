import 'package:drift/drift.dart';
import 'package:drift_flutter/drift_flutter.dart';
import 'package:eventcrew/features/workers/data/local/tables/workers_table.dart';
import 'package:eventcrew/features/workers/data/local/daos/workers_dao.dart';

part 'app_database.g.dart';

@DriftDatabase(
  tables: [Workers],
  daos: [WorkersDao],
)
class AppDatabase extends _$AppDatabase {
  AppDatabase([QueryExecutor? executor])
      : super(executor ?? driftDatabase(name: 'eventcrew'));

  @override
  int get schemaVersion => 1;
}