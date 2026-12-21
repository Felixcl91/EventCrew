import 'package:drift/native.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:eventcrew/core/database/app_database.dart';
import 'package:eventcrew/features/workers/data/repositories/worker_repository_impl.dart';
import 'package:eventcrew/features/workers/domain/entities/worker.dart';
import 'package:eventcrew/features/workers/domain/entities/worker_input.dart';
import 'package:eventcrew/features/workers/domain/repositories/worker_repository.dart';

import 'dart:async';

void main() {
  late AppDatabase database;
  late WorkerRepository repository;

  const input = WorkerInput(
    firstName: 'Marcos',
    lastName: 'Garcia',
    phone: '600000000',
    email: 'marcos@example.com',
    specialty: 'Montador',
    notes: 'Experiencia en ferias',
  );

  setUp(() {
    database = AppDatabase(NativeDatabase.memory());
    repository = WorkerRepositoryImpl(database.workersDao);
  });

  tearDown(() async {
    await database.close();
  });

  test('Returns an empty list initially', () async {
    final workers = await repository.getAllWorkers();

    expect(workers, isEmpty);
  });

  test('Creates and retrieves a domain worker', () async {
    final id = await repository.createWorker(input);
    final worker = await repository.getWorkerById(id);

    expect(worker, isA<Worker>());
    expect(worker!.id, id);
    expect(worker.fullName, 'Marcos Garcia');
    expect(worker.phone, input.phone);
    expect(worker.email, input.email);
    expect(worker.specialty, input.specialty);
    expect(worker.notes, input.notes);
    expect(worker.isActive, isTrue);
  });

  test('Returns a list of domain workers', () async {
    await repository.createWorker(input);

    final workers = await repository.getAllWorkers();

    expect(workers, hasLength(1));
    expect(workers.single, isA<Worker>());
    expect(workers.single.fullName, 'Marcos Garcia');
  });

  test('Returns null when worker does not exist', () async {
    final worker = await repository.getWorkerById(999);

    expect(worker, isNull);
  });

  test('Updates worker and clears optional fields', () async {
    final id = await repository.createWorker(input);
    final original = (await repository.getWorkerById(id))!;

    const updatedInput = WorkerInput(
      firstName: 'Mario',
      lastName: 'Garcia',
      phone: '611111111',
      isActive: false,
    );

    final result = await repository.updateWorker(id, updatedInput);

    final worker = (await repository.getWorkerById(id))!;

    expect(result, isTrue);
    expect(worker.id, id);
    expect(worker.fullName, 'Mario Garcia');
    expect(worker.phone, '611111111');
    expect(worker.email, isNull);
    expect(worker.specialty, isNull);
    expect(worker.notes, isNull);
    expect(worker.isActive, isFalse);
    expect(worker.createdAt, original.createdAt);
    expect(worker.updatedAt.isBefore(original.updatedAt), isFalse);
  });

  test('Returns false when updating a missing worker', () async {
    final result = await repository.updateWorker(999, input);

    expect(result, isFalse);
  });

  test('Deletes an existing worker', () async {
    final id = await repository.createWorker(input);

    final result = await repository.deleteWorker(id);

    expect(result, isTrue);
    expect(await repository.getWorkerById(id), isNull);
  });

  test('Returns false when deleting a missing worker', () async {
    final result = await repository.deleteWorker(999);

    expect(result, isFalse);
  });

  test('Stream emits domain workers after insertion', () async {
    final stream = StreamIterator(repository.watchAllWorkers());

    try {
      expect(await stream.moveNext(), isTrue);
      expect(stream.current, isEmpty);

      final nextEmission = stream.moveNext();

      await repository.createWorker(input);

      expect(await nextEmission, isTrue);
      expect(stream.current, hasLength(1));
      expect(stream.current.single, isA<Worker>());
      expect(stream.current.single.fullName, 'Marcos Garcia');
    } finally {
      await stream.cancel();
    }
  });
}
