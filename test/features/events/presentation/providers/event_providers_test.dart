import 'package:drift/native.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:eventcrew/core/database/app_database.dart';
import 'package:eventcrew/core/database/database_provider.dart';
import 'package:eventcrew/features/events/domain/entities/event_input.dart';
import 'package:eventcrew/features/events/domain/enums/event_type.dart';
import 'package:eventcrew/features/events/presentation/providers/event_providers.dart';

void main() {
  late AppDatabase database;
  late ProviderContainer container;

  setUp(() {
    database = AppDatabase(NativeDatabase.memory());

    container = ProviderContainer(
      overrides: [appDatabaseProvider.overrideWithValue(database)],
    );
  });

  tearDown(() async {
    container.dispose();
    await database.close();
  });

  EventInput createInput({String name = 'Montaje de escenario'}) {
    return EventInput(
      name: name,
      location: 'Oviedo',
      type: EventType.setup,
      startDateTime: DateTime(2027, 1, 15, 9),
      durationMinutes: 120,
    );
  }

  group('Event providers', () {
    test('eventsDaoProvider uses the shared database', () {
      final dao = container.read(eventsDaoProvider);

      expect(dao, same(database.eventsDao));
    });

    test('eventsProvider returns an empty list initially', () async {
      final subscription = container.listen(eventsProvider, (_, _) {});

      addTearDown(subscription.close);

      final events = await container.read(eventsProvider.future);

      expect(events, isEmpty);
    });

    test('eventsProvider returns existing events', () async {
      final repository = container.read(eventRepositoryProvider);

      final id = await repository.createEvent(createInput(), []);

      final subscription = container.listen(eventsProvider, (_, _) {});

      addTearDown(subscription.close);

      final events = await container.read(eventsProvider.future);

      expect(events, hasLength(1));
      expect(events.single.id, id);
      expect(events.single.name, 'Montaje de escenario');
    });

    test('eventDetailProvider returns an event with workers', () async {
      final repository = container.read(eventRepositoryProvider);

      final workerId = await database.workersDao.insertWorker(
        WorkersCompanion.insert(
          firstName: 'Ana',
          lastName: 'García',
          phone: '600123456',
        ),
      );

      final eventId = await repository.createEvent(createInput(), [workerId]);

      final provider = eventDetailProvider(eventId);

      final subscription = container.listen(provider, (_, _) {});

      addTearDown(subscription.close);

      final detail = await container.read(provider.future);

      expect(detail, isNotNull);
      expect(detail!.event.id, eventId);
      expect(detail.workerCount, 1);
      expect(detail.workers.single.id, workerId);
    });

    test('eventDetailProvider returns null for missing event', () async {
      final provider = eventDetailProvider(999999);

      final subscription = container.listen(provider, (_, _) {});

      addTearDown(subscription.close);

      final detail = await container.read(provider.future);

      expect(detail, isNull);
    });

    test('eventDetailProvider refreshes after invalidation', () async {
      final repository = container.read(eventRepositoryProvider);

      final id = await repository.createEvent(createInput(), []);

      final provider = eventDetailProvider(id);

      final subscription = container.listen(provider, (_, _) {});

      addTearDown(subscription.close);

      final original = await container.read(provider.future);

      expect(original!.event.name, 'Montaje de escenario');

      await repository.updateEvent(
        id,
        createInput(name: 'Evento actualizado'),
        [],
      );

      container.invalidate(provider);

      final updated = await container.read(provider.future);

      expect(updated!.event.name, 'Evento actualizado');
    });
  });
}
