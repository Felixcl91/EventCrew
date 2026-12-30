import 'package:drift/drift.dart' hide isNull;
import 'package:drift/native.dart';
import 'package:eventcrew/core/database/app_database.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  late AppDatabase database;

  setUp(() {
    database = AppDatabase(NativeDatabase.memory());
  });

  tearDown(() async {
    await database.close();
  });

  EventsCompanion createEvent({
    String type = 'setup',
    int durationMinutes = 360,
    Value<String> status = const Value.absent(),
  }) {
    return EventsCompanion.insert(
      name: 'Nissan IFEMA Madrid',
      location: 'IFEMA Madrid',
      type: type,
      startDateTime: DateTime(2027, 1, 15, 8),
      durationMinutes: durationMinutes,
      status: status,
    );
  }

  group('Events table constraints', () {
    test('inserts a valid event', () async {
      final id = await database.into(database.events).insert(createEvent());

      final event = await database.select(database.events).getSingle();

      expect(id, greaterThan(0));
      expect(event.id, id);
      expect(event.name, 'Nissan IFEMA Madrid');
      expect(event.location, 'IFEMA Madrid');
      expect(event.type, 'setup');
      expect(event.durationMinutes, 360);
      expect(event.startDateTime, DateTime(2027, 1, 15, 8));
    });

    test('uses pending as the default status', () async {
      await database.into(database.events).insert(createEvent());

      final event = await database.select(database.events).getSingle();

      expect(event.status, 'pending');
    });

    test('rejects zero duration', () async {
      await expectLater(
        database.into(database.events).insert(createEvent(durationMinutes: 0)),
        throwsA(
          predicate<Object>(
            (error) => error.toString().contains('CHECK constraint failed'),
          ),
        ),
      );

      expect(await database.select(database.events).get(), isEmpty);
    });

    test('rejects negative duration', () async {
      await expectLater(
        database
            .into(database.events)
            .insert(createEvent(durationMinutes: -60)),
        throwsA(
          predicate<Object>(
            (error) => error.toString().contains('CHECK constraint failed'),
          ),
        ),
      );

      expect(await database.select(database.events).get(), isEmpty);
    });

    test('rejects an invalid event type', () async {
      await expectLater(
        database.into(database.events).insert(createEvent(type: 'invalid')),
        throwsA(
          predicate<Object>(
            (error) => error.toString().contains('CHECK constraint failed'),
          ),
        ),
      );

      expect(await database.select(database.events).get(), isEmpty);
    });

    test('rejects an invalid event status', () async {
      await expectLater(
        database
            .into(database.events)
            .insert(createEvent(status: const Value('invalid'))),
        throwsA(
          predicate<Object>(
            (error) => error.toString().contains('CHECK constraint failed'),
          ),
        ),
      );

      expect(await database.select(database.events).get(), isEmpty);
    });

    test('accepts all supported event types', () async {
      const types = ['setup', 'teardown', 'other'];

      for (final type in types) {
        await database.into(database.events).insert(createEvent(type: type));
      }

      final events = await database.select(database.events).get();

      expect(events, hasLength(3));

      expect(events.map((event) => event.type), unorderedEquals(types));
    });

    test('accepts all supported event statuses', () async {
      const statuses = ['pending', 'inProgress', 'completed', 'cancelled'];

      for (final status in statuses) {
        await database
            .into(database.events)
            .insert(createEvent(status: Value(status)));
      }

      final events = await database.select(database.events).get();

      expect(events, hasLength(4));

      expect(events.map((event) => event.status), unorderedEquals(statuses));
    });

    test('allows nullable optional fields', () async {
      await database.into(database.events).insert(createEvent());

      final event = await database.select(database.events).getSingle();

      expect(event.client, isNull);
      expect(event.contactName, isNull);
      expect(event.contactPhone, isNull);
      expect(event.notes, isNull);
    });
  });
}
