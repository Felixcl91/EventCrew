import 'package:eventcrew/features/events/domain/entities/event.dart';
import 'package:eventcrew/features/events/domain/enums/event_status.dart';
import 'package:eventcrew/features/events/domain/enums/event_type.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  Event createEvent({DateTime? startDateTime, int durationMinutes = 360}) {
    return Event(
      id: 1,
      name: 'Nissan IFEMA Madrid',
      location: 'IFEMA Madrid',
      type: EventType.setup,
      startDateTime: startDateTime ?? DateTime(2027, 1, 15, 8),
      durationMinutes: durationMinutes,
      status: EventStatus.pending,
      createdAt: DateTime(2027, 1, 10),
      updatedAt: DateTime(2027, 1, 10),
    );
  }

  group('Event entity', () {
    test('preserves required event data', () {
      final event = createEvent();

      expect(event.id, 1);
      expect(event.name, 'Nissan IFEMA Madrid');
      expect(event.location, 'IFEMA Madrid');
      expect(event.type, EventType.setup);
      expect(event.status, EventStatus.pending);
      expect(event.durationMinutes, 360);
      expect(event.startDateTime, DateTime(2027, 1, 15, 8));
      expect(event.createdAt, DateTime(2027, 1, 10));
      expect(event.updatedAt, DateTime(2027, 1, 10));
    });

    test('calculates end date on the same day', () {
      final event = createEvent(
        startDateTime: DateTime(2027, 1, 15, 8),
        durationMinutes: 360,
      );

      expect(event.endDateTime, DateTime(2027, 1, 15, 14));
    });

    test('calculates end date across midnight', () {
      final event = createEvent(
        startDateTime: DateTime(2027, 1, 15, 22),
        durationMinutes: 240,
      );

      expect(event.endDateTime, DateTime(2027, 1, 16, 2));
    });

    test('calculates end date across months', () {
      final event = createEvent(
        startDateTime: DateTime(2027, 1, 31, 22),
        durationMinutes: 240,
      );

      expect(event.endDateTime, DateTime(2027, 2, 1, 2));
    });

    test('calculates end date across years', () {
      final event = createEvent(
        startDateTime: DateTime(2027, 12, 31, 22),
        durationMinutes: 240,
      );

      expect(event.endDateTime, DateTime(2028, 1, 1, 2));
    });

    test('allows nullable optional fields', () {
      final event = createEvent();

      expect(event.client, isNull);
      expect(event.contactName, isNull);
      expect(event.contactPhone, isNull);
      expect(event.notes, isNull);
    });
  });
}
