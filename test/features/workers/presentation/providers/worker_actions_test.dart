import 'package:drift/native.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:eventcrew/core/database/app_database.dart';
import 'package:eventcrew/core/database/database_provider.dart';
import 'package:eventcrew/features/workers/domain/entities/worker_input.dart';
import 'package:eventcrew/features/workers/presentation/providers/worker_providers.dart';

void main() {
  late AppDatabase database;
  late ProviderContainer container;

  const input = WorkerInput(
    firstName: 'Marcos',
    lastName: 'Garcia',
    phone: '600000001',
    specialty: 'Montador',
  );

  setUp(() {
    database = AppDatabase(NativeDatabase.memory());

    container = ProviderContainer(
      overrides: [appDatabaseProvider.overrideWithValue(database)],
    );
  });

  tearDown(() async {
    container.dispose();
    await database.close();
  });

  test('Initial state completes without errors', () async {
    await container.read(workerActionsProvider.future);

    final state = container.read(workerActionsProvider);

    expect(state.hasValue, isTrue);
    expect(state.isLoading, isFalse);
    expect(state.hasError, isFalse);
  });

  test('Creates a worker successfully', () async {
    await container.read(workerActionsProvider.future);

    final actions = container.read(workerActionsProvider.notifier);

    await actions.createWorker(input);

    final state = container.read(workerActionsProvider);

    final repository = container.read(workerRepositoryProvider);

    final workers = await repository.getAllWorkers();

    expect(state.hasError, isFalse);
    expect(state.isLoading, isFalse);
    expect(state.hasValue, isTrue);

    expect(workers, hasLength(1));
    expect(workers.single.fullName, 'Marcos Garcia');
    expect(workers.single.phone, '600000001');
  });

  test('Emits loading state while creating a worker', () async {
    await container.read(workerActionsProvider.future);

    final actions = container.read(workerActionsProvider.notifier);

    final operation = actions.createWorker(input);

    expect(container.read(workerActionsProvider).isLoading, isTrue);

    await operation;

    expect(container.read(workerActionsProvider).isLoading, isFalse);
  });

  test('Handles errors when creating an invalid worker', () async {
    await container.read(workerActionsProvider.future);

    const invalidInput = WorkerInput(
      firstName: '',
      lastName: 'Garcia',
      phone: '600000001',
    );

    final actions = container.read(workerActionsProvider.notifier);

    await actions.createWorker(invalidInput);

    final state = container.read(workerActionsProvider);

    final repository = container.read(workerRepositoryProvider);

    expect(state.hasError, isTrue);
    expect(state.isLoading, isFalse);
    expect(await repository.getAllWorkers(), isEmpty);
  });

  test('Updates an existing worker successfully', () async {
    await container.read(workerActionsProvider.future);

    final repository = container.read(workerRepositoryProvider);
    final actions = container.read(workerActionsProvider.notifier);

    final id = await repository.createWorker(input);

    const updatedInput = WorkerInput(
      firstName: 'Marcos',
      lastName: 'Garcia',
      phone: '600000010',
      specialty: 'Responsable de montaje',
      isActive: false,
    );

    await actions.updateWorker(id, updatedInput);

    final state = container.read(workerActionsProvider);
    final worker = await repository.getWorkerById(id);

    expect(state.hasError, isFalse);
    expect(state.isLoading, isFalse);
    expect(worker, isNotNull);
    expect(worker!.id, id);
    expect(worker.phone, '600000010');
    expect(worker.specialty, 'Responsable de montaje');
    expect(worker.isActive, isFalse);
    expect(await repository.getAllWorkers(), hasLength(1));
  });

  test('Handles errors when updating a missing worker', () async {
    await container.read(workerActionsProvider.future);

    final actions = container.read(workerActionsProvider.notifier);

    await actions.updateWorker(999, input);

    final state = container.read(workerActionsProvider);

    expect(state.hasError, isTrue);
    expect(state.isLoading, isFalse);
    expect(state.error, isA<StateError>());
  });

  test('Emits loading state while updating a worker', () async {
    await container.read(workerActionsProvider.future);

    final repository = container.read(workerRepositoryProvider);
    final actions = container.read(workerActionsProvider.notifier);

    final id = await repository.createWorker(input);

    final operation = actions.updateWorker(id, input);

    expect(container.read(workerActionsProvider).isLoading, isTrue);

    await operation;

    expect(container.read(workerActionsProvider).isLoading, isFalse);

    expect(container.read(workerActionsProvider).hasError, isFalse);
  });

  test('Deletes an existing worker successfully', () async {
    await container.read(workerActionsProvider.future);

    final repository = container.read(workerRepositoryProvider);
    final actions = container.read(workerActionsProvider.notifier);

    final id = await repository.createWorker(input);

    await actions.deleteWorker(id);

    final state = container.read(workerActionsProvider);

    expect(state.hasError, isFalse);
    expect(state.isLoading, isFalse);
    expect(await repository.getWorkerById(id), isNull);
    expect(await repository.getAllWorkers(), isEmpty);
  });

  test('Handles errors when deleting a missing worker', () async {
    await container.read(workerActionsProvider.future);

    final actions = container.read(workerActionsProvider.notifier);

    await actions.deleteWorker(999);

    final state = container.read(workerActionsProvider);

    expect(state.hasError, isTrue);
    expect(state.isLoading, isFalse);
    expect(state.error, isA<StateError>());
  });

  test('Emits loading state while deleting a worker', () async {
    await container.read(workerActionsProvider.future);

    final repository = container.read(workerRepositoryProvider);
    final actions = container.read(workerActionsProvider.notifier);

    final id = await repository.createWorker(input);

    final operation = actions.deleteWorker(id);

    expect(container.read(workerActionsProvider).isLoading, isTrue);

    await operation;

    expect(container.read(workerActionsProvider).isLoading, isFalse);

    expect(container.read(workerActionsProvider).hasError, isFalse);
  });

  test('Prevents simultaneous worker creation', () async {
    await container.read(workerActionsProvider.future);

    final repository = container.read(workerRepositoryProvider);
    final actions = container.read(workerActionsProvider.notifier);

    final firstOperation = actions.createWorker(input);
    final secondOperation = actions.createWorker(input);

    await Future.wait([firstOperation, secondOperation]);

    final workers = await repository.getAllWorkers();
    final state = container.read(workerActionsProvider);

    expect(workers, hasLength(1));
    expect(state.isLoading, isFalse);
    expect(state.hasError, isFalse);
  });

  test('Prevents deletion while updating a worker', () async {
    await container.read(workerActionsProvider.future);

    final repository = container.read(workerRepositoryProvider);
    final actions = container.read(workerActionsProvider.notifier);

    final id = await repository.createWorker(input);

    const updatedInput = WorkerInput(
      firstName: 'Marcos',
      lastName: 'Garcia',
      phone: '600000010',
    );

    final updateOperation = actions.updateWorker(id, updatedInput);

    final deleteOperation = actions.deleteWorker(id);

    await Future.wait([updateOperation, deleteOperation]);

    final worker = await repository.getWorkerById(id);
    final state = container.read(workerActionsProvider);

    expect(worker, isNotNull);
    expect(worker!.phone, '600000010');
    expect(state.isLoading, isFalse);
    expect(state.hasError, isFalse);
  });

  test('Allows sequential worker creation', () async {
    await container.read(workerActionsProvider.future);

    final repository = container.read(workerRepositoryProvider);
    final actions = container.read(workerActionsProvider.notifier);

    await actions.createWorker(input);

    const secondInput = WorkerInput(
      firstName: 'Ana',
      lastName: 'Martinez',
      phone: '600000002',
    );

    await actions.createWorker(secondInput);

    final workers = await repository.getAllWorkers();
    final state = container.read(workerActionsProvider);

    expect(workers, hasLength(2));
    expect(state.isLoading, isFalse);
    expect(state.hasError, isFalse);
  });
}
