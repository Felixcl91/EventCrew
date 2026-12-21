import 'package:drift/drift.dart';
import 'package:eventcrew/core/database/app_database.dart';
import 'package:eventcrew/features/workers/data/local/tables/workers_table.dart';

part 'workers_dao.g.dart';

@DriftAccessor(tables: [Workers])
class WorkersDao extends DatabaseAccessor<AppDatabase> with _$WorkersDaoMixin {
  WorkersDao(super.db);

  Future<List<WorkerData>> getAllWorkers() {
    return (select(workers)..orderBy([
          (t) => OrderingTerm.asc(t.firstName),
          (t) => OrderingTerm.asc(t.lastName),
        ]))
        .get();
  }

  Stream<List<WorkerData>> watchAllWorkers() {
    return (select(workers)..orderBy([
          (t) => OrderingTerm.asc(t.firstName),
          (t) => OrderingTerm.asc(t.lastName),
        ]))
        .watch();
  }

  Future<WorkerData?> getWorkerById(int id) {
    return (select(workers)..where((t) => t.id.equals(id))).getSingleOrNull();
  }

  Future<int> insertWorker(WorkersCompanion worker) {
    return into(workers).insert(worker);
  }

  Future<bool> updateWorker(WorkerData worker) {
    return update(workers).replace(worker.copyWith(updatedAt: DateTime.now()));
  }

  Future<int> deleteWorker(int id) {
    return (delete(workers)..where((t) => t.id.equals(id))).go();
  }
}
