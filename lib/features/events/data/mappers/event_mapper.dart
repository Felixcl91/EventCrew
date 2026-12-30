import 'package:drift/drift.dart';
import 'package:eventcrew/core/database/app_database.dart';
import 'package:eventcrew/features/events/domain/entities/event.dart';
import 'package:eventcrew/features/events/domain/entities/event_input.dart';
import 'package:eventcrew/features/events/domain/enums/event_status.dart';
import 'package:eventcrew/features/events/domain/enums/event_type.dart';

class EventMapper {
  static Event toDomain(EventData data) {
    return Event(
      id: data.id,
      name: data.name,
      client: data.client,
      location: data.location,
      type: EventType.values.byName(data.type),
      startDateTime: data.startDateTime,
      durationMinutes: data.durationMinutes,
      status: EventStatus.values.byName(data.status),
      contactName: data.contactName,
      contactPhone: data.contactPhone,
      notes: data.notes,
      createdAt: data.createdAt,
      updatedAt: data.updatedAt,
    );
  }

  static EventsCompanion toCompanion(EventInput input) {
    return EventsCompanion.insert(
      name: input.name,
      client: Value(input.client),
      location: input.location,
      type: input.type.name,
      startDateTime: input.startDateTime,
      durationMinutes: input.durationMinutes,
      status: Value(input.status.name),
      contactName: Value(input.contactName),
      contactPhone: Value(input.contactPhone),
      notes: Value(input.notes),
    );
  }

  static EventData toUpdatedData(EventData original, EventInput input) {
    return EventData(
      id: original.id,
      name: input.name,
      client: input.client,
      location: input.location,
      type: input.type.name,
      startDateTime: input.startDateTime,
      durationMinutes: input.durationMinutes,
      status: input.status.name,
      contactName: input.contactName,
      contactPhone: input.contactPhone,
      notes: input.notes,
      createdAt: original.createdAt,
      updatedAt: original.updatedAt,
    );
  }
}
