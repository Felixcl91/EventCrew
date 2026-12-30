import 'package:eventcrew/features/events/domain/entities/event.dart';
import 'package:eventcrew/features/events/domain/entities/event_input.dart';
import 'package:eventcrew/features/events/domain/entities/event_with_workers.dart';

abstract class EventRepository {
  Future<List<Event>> getAllEvents();

  Stream<List<Event>> watchAllEvents();

  Future<Event?> getEventById(int id);

  Future<EventWithWorkers?> getEventWithWorkers(int id);

  Future<int> createEvent(EventInput input, List<int> workerIds);

  Future<bool> updateEvent(int id, EventInput input, List<int> workerIds);

  Future<bool> deleteEvent(int id);
}
