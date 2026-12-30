import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:eventcrew/core/database/database_provider.dart';
import 'package:eventcrew/features/events/data/local/daos/events_dao.dart';
import 'package:eventcrew/features/events/data/repositories/event_repository_impl.dart';
import 'package:eventcrew/features/events/domain/entities/event.dart';
import 'package:eventcrew/features/events/domain/repositories/event_repository.dart';
import 'package:eventcrew/features/events/domain/entities/event_with_workers.dart';
import 'package:eventcrew/features/events/domain/entities/event_input.dart';
import 'package:eventcrew/features/events/domain/enums/event_status.dart';

final eventsDaoProvider = Provider<EventsDao>((ref) {
  final database = ref.watch(appDatabaseProvider);

  return database.eventsDao;
});

final eventRepositoryProvider = Provider<EventRepository>((ref) {
  final dao = ref.watch(eventsDaoProvider);

  return EventRepositoryImpl(dao);
});

final eventsProvider = StreamProvider<List<Event>>((ref) {
  final repository = ref.watch(eventRepositoryProvider);

  return repository.watchAllEvents();
});

final eventDetailProvider = FutureProvider.autoDispose
    .family<EventWithWorkers?, int>((ref, eventId) async {
      final repository = ref.watch(eventRepositoryProvider);

      return repository.getEventWithWorkers(eventId);
    });

final eventActionsProvider = AsyncNotifierProvider<EventActions, void>(
  EventActions.new,
);

class EventActions extends AsyncNotifier<void> {
  @override
  Future<void> build() async {}

  Future<void> createEvent(EventInput input, List<int> workerIds) async {
    if (state.isLoading) return;

    state = const AsyncLoading();

    state = await AsyncValue.guard(() async {
      final repository = ref.read(eventRepositoryProvider);

      await repository.createEvent(input, workerIds);
    });
  }

  Future<void> updateEvent(
    int id,
    EventInput input,
    List<int> workerIds,
  ) async {
    if (state.isLoading) return;

    state = const AsyncLoading();

    state = await AsyncValue.guard(() async {
      final repository = ref.read(eventRepositoryProvider);

      final updated = await repository.updateEvent(id, input, workerIds);

      if (!updated) {
        throw StateError('Event not found');
      }

      ref.invalidate(eventDetailProvider(id));
    });
  }

  Future<void> deleteEvent(int id) async {
    if (state.isLoading) return;

    state = const AsyncLoading();

    state = await AsyncValue.guard(() async {
      final repository = ref.read(eventRepositoryProvider);

      final deleted = await repository.deleteEvent(id);

      if (!deleted) {
        throw StateError('Event not found');
      }

      ref.invalidate(eventDetailProvider(id));
    });
  }

  Future<void> changeEventStatus(int id, EventStatus status) async {
    if (state.isLoading) return;

    state = const AsyncLoading();

    state = await AsyncValue.guard(() async {
      final repository = ref.read(eventRepositoryProvider);

      final detail = await repository.getEventWithWorkers(id);

      if (detail == null) {
        throw StateError('Event not found');
      }

      final event = detail.event;

      if (!event.status.canTransitionTo(status)) {
        throw StateError('Invalid event status transition');
      }

      final input = EventInput(
        name: event.name,
        client: event.client,
        location: event.location,
        type: event.type,
        startDateTime: event.startDateTime,
        durationMinutes: event.durationMinutes,
        status: status,
        contactName: event.contactName,
        contactPhone: event.contactPhone,
        notes: event.notes,
      );

      final updated = await repository.updateEvent(
        id,
        input,
        detail.workers.map((worker) => worker.id).toList(),
      );

      if (!updated) {
        throw StateError('Event not found');
      }

      ref.invalidate(eventDetailProvider(id));
    });
  }
}
