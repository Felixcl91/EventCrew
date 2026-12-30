import 'package:eventcrew/features/events/domain/enums/event_type.dart';
import 'package:eventcrew/features/events/domain/enums/event_status.dart';

class EventInput {
  final String name;
  final String? client;
  final String location;
  final EventType type;
  final DateTime startDateTime;
  final int durationMinutes;
  final EventStatus status;
  final String? contactName;
  final String? contactPhone;
  final String? notes;

  const EventInput({
    required this.name,
    this.client,
    required this.location,
    required this.type,
    required this.startDateTime,
    required this.durationMinutes,
    this.status = EventStatus.pending,
    this.contactName,
    this.contactPhone,
    this.notes,
  });
}
