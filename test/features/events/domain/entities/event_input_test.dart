import 'package:eventcrew/features/events/domain/entities/event_input.dart';
import 'package:eventcrew/features/events/domain/enums/event_status.dart';
import 'package:eventcrew/features/events/domain/enums/event_type.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  group('EventInput entity', () {
    test('uses pending as the default status', () {
      final input = EventInput(
        name: 'Nissan IFEMA Madrid',
        location: 'IFEMA Madrid',
        type: EventType.setup,
        startDateTime: DateTime(2027, 1, 15, 8),
        durationMinutes: 360,
      );

      expect(input.status, EventStatus.pending);
    });

    test('allows an explicit status', () {
      final input = EventInput(
        name: 'Nissan IFEMA Madrid',
        location: 'IFEMA Madrid',
        type: EventType.setup,
        startDateTime: DateTime(2027, 1, 15, 8),
        durationMinutes: 360,
        status: EventStatus.completed,
      );

      expect(input.status, EventStatus.completed);
    });

    test('preserves all input data', () {
      final input = EventInput(
        name: 'Nissan IFEMA Madrid',
        client: 'Nissan',
        location: 'IFEMA Madrid',
        type: EventType.teardown,
        startDateTime: DateTime(2027, 1, 15, 20),
        durationMinutes: 240,
        status: EventStatus.inProgress,
        contactName: 'Carlos',
        contactPhone: '600000003',
        notes: 'Acceso por el pabellón 4',
      );

      expect(input.name, 'Nissan IFEMA Madrid');
      expect(input.client, 'Nissan');
      expect(input.location, 'IFEMA Madrid');
      expect(input.type, EventType.teardown);
      expect(input.startDateTime, DateTime(2027, 1, 15, 20));
      expect(input.durationMinutes, 240);
      expect(input.status, EventStatus.inProgress);
      expect(input.contactName, 'Carlos');
      expect(input.contactPhone, '600000003');
      expect(input.notes, 'Acceso por el pabellón 4');
    });

    test('allows nullable optional fields', () {
      final input = EventInput(
        name: 'Nissan IFEMA Madrid',
        location: 'IFEMA Madrid',
        type: EventType.setup,
        startDateTime: DateTime(2027, 1, 15, 8),
        durationMinutes: 360,
      );

      expect(input.client, isNull);
      expect(input.contactName, isNull);
      expect(input.contactPhone, isNull);
      expect(input.notes, isNull);
    });
  });
}
