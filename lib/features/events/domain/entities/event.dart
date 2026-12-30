import 'package:eventcrew/features/events/domain/enums/event_type.dart';
import 'package:eventcrew/features/events/domain/enums/event_status.dart';

class Event {
  final int id;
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
  final DateTime createdAt;
  final DateTime updatedAt;

  const Event({
    required this.id,
    required this.name,
    this.client,
    required this.location,
    required this.type,
    required this.startDateTime,
    required this.durationMinutes,
    required this.status,
    this.contactName,
    this.contactPhone,
    this.notes,
    required this.createdAt,
    required this.updatedAt,
  });

  DateTime get endDateTime {
    return startDateTime.add(Duration(minutes: durationMinutes));
  }
}
