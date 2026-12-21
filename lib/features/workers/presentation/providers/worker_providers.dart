import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:eventcrew/core/database/database_provider.dart';
import 'package:eventcrew/features/workers/data/local/daos/workers_dao.dart';
import 'package:eventcrew/features/workers/data/repositories/worker_repository_impl.dart';
import 'package:eventcrew/features/workers/domain/entities/worker.dart';
import 'package:eventcrew/features/workers/domain/repositories/worker_repository.dart';
import 'package:eventcrew/features/workers/domain/entities/worker_input.dart';

final workersDaoProvider = Provider<WorkersDao>((ref) {
  final database = ref.watch(appDatabaseProvider);

  return database.workersDao;
});

final workerRepositoryProvider = Provider<WorkerRepository>((ref) {
  final dao = ref.watch(workersDaoProvider);

  return WorkerRepositoryImpl(dao);
});

final workersProvider = StreamProvider<List<Worker>>((ref) {
  final repository = ref.watch(workerRepositoryProvider);

  return repository.watchAllWorkers();
});

final workerActionsProvider = AsyncNotifierProvider<WorkerActions, void>(
  WorkerActions.new,
);

class WorkerActions extends AsyncNotifier<void> {
  @override
  Future<void> build() async {}

  Future<void> createWorker(WorkerInput input) async {
    if (state.isLoading) return;

    state = const AsyncLoading();

    state = await AsyncValue.guard(() async {
      final repository = ref.read(workerRepositoryProvider);

      await repository.createWorker(input);
    });
  }

  Future<void> updateWorker(
      int id,
      WorkerInput input,
      ) async {
    if (state.isLoading) return;

    state = const AsyncLoading();

    state = await AsyncValue.guard(() async {
      final repository = ref.read(workerRepositoryProvider);

      final updated = await repository.updateWorker(
        id,
        input,
      );

      if (!updated) {
        throw StateError('Worker not found');
      }
    });
  }

  Future<void> deleteWorker(int id) async {
    if (state.isLoading) return;

    state = const AsyncLoading();

    state = await AsyncValue.guard(() async {
      final repository = ref.read(workerRepositoryProvider);

      final deleted = await repository.deleteWorker(id);

      if (!deleted) {
        throw StateError('Worker not found');
      }
    });
  }
}
