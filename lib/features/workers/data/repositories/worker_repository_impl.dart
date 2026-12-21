import 'package:eventcrew/features/workers/data/local/daos/workers_dao.dart';
import 'package:eventcrew/features/workers/data/mappers/worker_mapper.dart';
import 'package:eventcrew/features/workers/domain/entities/worker.dart';
import 'package:eventcrew/features/workers/domain/entities/worker_input.dart';
import 'package:eventcrew/features/workers/domain/repositories/worker_repository.dart';

class WorkerRepositoryImpl implements WorkerRepository {
  final WorkersDao _dao;

  WorkerRepositoryImpl(this._dao);

  @override
  Future<List<Worker>> getAllWorkers() async {
    final workers = await _dao.getAllWorkers();

    return workers.map(WorkerMapper.toDomain).toList();
  }

  @override
  Stream<List<Worker>> watchAllWorkers() {
    return _dao.watchAllWorkers().map(
      (workers) => workers.map(WorkerMapper.toDomain).toList(),
    );
  }

  @override
  Future<Worker?> getWorkerById(int id) async {
    final worker = await _dao.getWorkerById(id);

    return worker == null ? null : WorkerMapper.toDomain(worker);
  }

  @override
  Future<int> createWorker(WorkerInput input) {
    return _dao.insertWorker(WorkerMapper.toCompanion(input));
  }

  @override
  Future<bool> updateWorker(int id, WorkerInput input) async {
    final existing = await _dao.getWorkerById(id);

    if (existing == null) {
      return false;
    }

    final updated = WorkerMapper.toUpdatedData(existing, input);

    return _dao.updateWorker(updated);
  }

  @override
  Future<bool> deleteWorker(int id) async {
    final deletedRows = await _dao.deleteWorker(id);

    return deletedRows > 0;
  }
}
