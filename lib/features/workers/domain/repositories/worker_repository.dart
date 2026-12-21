import 'package:eventcrew/features/workers/domain/entities/worker.dart';
import 'package:eventcrew/features/workers/domain/entities/worker_input.dart';

abstract interface class WorkerRepository {
  Future<List<Worker>> getAllWorkers();

  Stream<List<Worker>> watchAllWorkers();

  Future<Worker?> getWorkerById(int id);

  Future<int> createWorker(WorkerInput input);

  Future<bool> updateWorker(int id, WorkerInput input);

  Future<bool> deleteWorker(int id);
}
