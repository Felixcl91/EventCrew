import 'package:drift/native.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:eventcrew/core/database/app_database.dart';

void main() {
  late AppDatabase database;

  setUp(() {
    database = AppDatabase(NativeDatabase.memory());
  });

  tearDown(() async {
    await database.close();
  });

  test('Workers table is initially empty', () async {
    final workers = await database.select(database.workers).get();

    expect(workers, isEmpty);
  });

  test('Worker can be inserted and retrieved', () async {
    final id = await database
        .into(database.workers)
        .insert(
          WorkersCompanion.insert(
            firstName: 'Marcos',
            lastName: 'Garcia',
            phone: '600000000',
          ),
        );

    final workers = await database.select(database.workers).get();

    expect(workers, hasLength(1));

    final worker = workers.single;

    expect(worker.id, id);
    expect(worker.firstName, 'Marcos');
    expect(worker.lastName, 'Garcia');
    expect(worker.phone, '600000000');
    expect(worker.isActive, isTrue);
    expect(worker.email, isNull);
    expect(worker.specialty, isNull);
    expect(worker.notes, isNull);
  });
}
