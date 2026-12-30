import 'package:eventcrew/features/events/data/local/daos/events_dao.dart';
import 'package:eventcrew/features/events/data/mappers/event_mapper.dart';
import 'package:eventcrew/features/events/domain/entities/event.dart';
import 'package:eventcrew/features/events/domain/entities/event_input.dart';
import 'package:eventcrew/features/events/domain/entities/event_with_workers.dart';
import 'package:eventcrew/features/events/domain/repositories/event_repository.dart';
import 'package:eventcrew/features/workers/data/mappers/worker_mapper.dart';

class EventRepositoryImpl implements EventRepository {
  final EventsDao _dao;

  EventRepositoryImpl(this._dao);

  @override
  Future<List<Event>> getAllEvents() async {
    final events = await _dao.getAllEvents();

    return events.map(EventMapper.toDomain).toList();
  }

  @override
  Stream<List<Event>> watchAllEvents() {
    return _dao.watchAllEvents().map(
      (events) => events.map(EventMapper.toDomain).toList(),
    );
  }

  @override
  Future<Event?> getEventById(int id) async {
    final event = await _dao.getEventById(id);

    return event == null ? null : EventMapper.toDomain(event);
  }

  @override
  Future<EventWithWorkers?> getEventWithWorkers(int id) {
    return _dao.transaction(() async {
      final event = await _dao.getEventById(id);

      if (event == null) {
        return null;
      }

      final workers = await _dao.getWorkersForEvent(id);

      return EventWithWorkers(
        event: EventMapper.toDomain(event),
        workers: workers.map(WorkerMapper.toDomain).toList(),
      );
    });
  }

  @override
  Future<int> createEvent(EventInput input, List<int> workerIds) {
    return _dao.insertEventWithWorkers(
      EventMapper.toCompanion(input),
      workerIds,
    );
  }

  @override
  Future<bool> updateEvent(int id, EventInput input, List<int> workerIds) {
    return _dao.transaction(() async {
      final original = await _dao.getEventById(id);

      if (original == null) {
        return false;
      }

      final updated = EventMapper.toUpdatedData(original, input);

      return _dao.updateEventWithWorkers(updated, workerIds);
    });
  }

  @override
  Future<bool> deleteEvent(int id) async {
    final deleted = await _dao.deleteEvent(id);

    return deleted > 0;
  }
}
