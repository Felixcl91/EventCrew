import 'dart:io';

import 'package:drift/native.dart';
import 'package:eventcrew/core/database/app_database.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:drift/drift.dart';

/// Simulates the database schema used in Sprint 2.
class LegacyDatabase extends AppDatabase {
  LegacyDatabase(File file) : super(NativeDatabase(file));

  @override
  int get schemaVersion => 1;

  @override
  MigrationStrategy get migration => MigrationStrategy(
    onCreate: (m) async {
      await m.createTable(workers);
    },
  );
}

void main() {
  late Directory tempDirectory;
  late File databaseFile;

  setUp(() async {
    tempDirectory = await Directory.systemTemp.createTemp(
      'eventcrew_migration_test_',
    );

    databaseFile = File(
      '${tempDirectory.path}${Platform.pathSeparator}eventcrew.sqlite',
    );
  });

  tearDown(() async {
    await tempDirectory.delete(recursive: true);
  });

  Future<void> createLegacyDatabase() async {
    final database = LegacyDatabase(databaseFile);

    try {
      await database.workersDao.insertWorker(
        WorkersCompanion.insert(
          firstName: 'Marcos',
          lastName: 'García López',
          phone: '600000001',
        ),
      );
    } finally {
      await database.close();
    }
  }

  group('Database migration from version 1 to 2', () {
    test('preserves existing workers', () async {
      await createLegacyDatabase();

      final database = AppDatabase(NativeDatabase(databaseFile));

      try {
        final workers = await database.workersDao.getAllWorkers();

        expect(workers, hasLength(1));

        final worker = workers.single;

        expect(worker.id, 1);
        expect(worker.firstName, 'Marcos');
        expect(worker.lastName, 'García López');
        expect(worker.phone, '600000001');
        expect(worker.isActive, isTrue);
      } finally {
        await database.close();
      }
    });

    test('creates the new event tables', () async {
      await createLegacyDatabase();

      final database = AppDatabase(NativeDatabase(databaseFile));

      try {
        final events = await database.select(database.events).get();

        final assignments = await database.select(database.eventWorkers).get();

        expect(events, isEmpty);
        expect(assignments, isEmpty);
      } finally {
        await database.close();
      }
    });

    test('updates the stored schema version to 2', () async {
      await createLegacyDatabase();

      final database = AppDatabase(NativeDatabase(databaseFile));

      try {
        final result = await database
            .customSelect('PRAGMA user_version')
            .getSingle();

        expect(result.read<int>('user_version'), 2);
      } finally {
        await database.close();
      }
    });

    test('enables foreign key enforcement', () async {
      await createLegacyDatabase();

      final database = AppDatabase(NativeDatabase(databaseFile));

      try {
        final result = await database
            .customSelect('PRAGMA foreign_keys')
            .getSingle();

        expect(result.read<int>('foreign_keys'), 1);
      } finally {
        await database.close();
      }
    });

    test('preserves data when reopening the database', () async {
      await createLegacyDatabase();

      final firstDatabase = AppDatabase(NativeDatabase(databaseFile));

      try {
        await firstDatabase.workersDao.getAllWorkers();
      } finally {
        await firstDatabase.close();
      }

      final reopenedDatabase = AppDatabase(NativeDatabase(databaseFile));

      try {
        final workers = await reopenedDatabase.workersDao.getAllWorkers();

        expect(workers, hasLength(1));
        expect(workers.single.firstName, 'Marcos');

        final events = await reopenedDatabase
            .select(reopenedDatabase.events)
            .get();

        expect(events, isEmpty);
      } finally {
        await reopenedDatabase.close();
      }
    });
  });
}
