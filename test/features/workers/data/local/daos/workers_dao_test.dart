import 'package:drift/native.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:eventcrew/core/database/app_database.dart';
import 'package:eventcrew/features/workers/data/local/daos/workers_dao.dart';

void main() {
  late AppDatabase database;
  late WorkersDao dao;

  setUp(() {
    database = AppDatabase(NativeDatabase.memory());
    dao = database.workersDao;
  });

  tearDown(() async {
    await database.close();
  });

  Future<int> insertTestWorker({
    String firstName = 'Marcos',
    String lastName = 'Garcia',
    String phone = '600000000',
  }) {
    return dao.insertWorker(
      WorkersCompanion.insert(
        firstName: firstName,
        lastName: lastName,
        phone: phone,
      ),
    );
  }

  test('Returns an empty list when there are no workers', () async {
    final workers = await dao.getAllWorkers();

    expect(workers, isEmpty);
  });

  test('Inserts and retrieves a worker by ID', () async {
    final id = await insertTestWorker();

    final worker = await dao.getWorkerById(id);

    expect(worker, isNotNull);
    expect(worker!.id, id);
    expect(worker.firstName, 'Marcos');
    expect(worker.lastName, 'Garcia');
    expect(worker.phone, '600000000');
    expect(worker.isActive, isTrue);
  });

  test('Returns null when worker does not exist', () async {
    final worker = await dao.getWorkerById(999);

    expect(worker, isNull);
  });

  test('Returns workers ordered by first and last name', () async {
    await insertTestWorker(firstName: 'Marcos');
    await insertTestWorker(
      firstName: 'Ana',
      lastName: 'Lopez',
    );
    await insertTestWorker(
      firstName: 'Ana',
      lastName: 'Garcia',
    );

    final workers = await dao.getAllWorkers();

    expect(
      workers.map((worker) => '${worker.firstName} ${worker.lastName}'),
      orderedEquals([
        'Ana Garcia',
        'Ana Lopez',
        'Marcos Garcia',
      ]),
    );
  });

  test('Updates an existing worker', () async {
    final id = await insertTestWorker();
    final worker = (await dao.getWorkerById(id))!;

    final result = await dao.updateWorker(
      worker.copyWith(
        firstName: 'Mario',
        phone: '611111111',
      ),
    );

    final updatedWorker = await dao.getWorkerById(id);

    expect(result, isTrue);
    expect(updatedWorker!.firstName, 'Mario');
    expect(updatedWorker.phone, '611111111');
    expect(updatedWorker.createdAt, worker.createdAt);
  });

  test('Deletes an existing worker', () async {
    final id = await insertTestWorker();

    final deletedRows = await dao.deleteWorker(id);
    final worker = await dao.getWorkerById(id);

    expect(deletedRows, 1);
    expect(worker, isNull);
  });

  test('Stream emits updated workers after insertion', () async {
    final expectation = expectLater(
      dao.watchAllWorkers(),
      emitsInOrder([
        isEmpty,
        allOf(
          hasLength(1),
          everyElement(
            isA<WorkerData>().having(
                  (worker) => worker.firstName,
              'firstName',
              'Marcos',
            ),
          ),
        ),
      ]),
    );

    await dao.watchAllWorkers().first;
    await insertTestWorker();

    await expectation;
  });
}
