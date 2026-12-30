import 'package:flutter_test/flutter_test.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:eventcrew/app/app.dart';
import 'package:eventcrew/app/router/app_router.dart';
import 'package:eventcrew/features/home/presentation/widgets/stat_card.dart';
import 'package:eventcrew/features/workers/domain/entities/worker.dart';
import 'package:eventcrew/features/workers/presentation/providers/worker_providers.dart';
import 'package:eventcrew/features/events/presentation/providers/event_providers.dart';

void main() {
  setUp(() {
    AppRouter.router.go('/');
  });

  testWidgets('Home screen displays dashboard', (tester) async {
    await tester.pumpWidget(
      ProviderScope(
        overrides: [
          workersProvider.overrideWith(
            (ref) => Stream<List<Worker>>.value(const <Worker>[]),
          ),
          eventsProvider.overrideWith((ref) => Stream.value([])),
        ],
        child: const EventCrewApp(),
      ),
    );

    await tester.pumpAndSettle();

    expect(find.text('EventCrew'), findsOneWidget);
    expect(find.text('Panel de control'), findsOneWidget);
    expect(find.byType(StatCard), findsNWidgets(4));
    expect(find.text('0'), findsNWidgets(4));
    expect(find.text('No hay próximos eventos'), findsOneWidget);
  });

  testWidgets('Navigation between main screens works', (tester) async {
    await tester.pumpWidget(
      ProviderScope(
        overrides: [
          workersProvider.overrideWith(
            (ref) => Stream<List<Worker>>.value(const <Worker>[]),
          ),
          eventsProvider.overrideWith((ref) => Stream.value([])),
        ],
        child: const EventCrewApp(),
      ),
    );

    await tester.pumpAndSettle();

    // Events
    await tester.tap(find.text('Eventos'));
    await tester.pumpAndSettle();

    expect(find.text('No hay eventos'), findsOneWidget);

    // Workers
    await tester.tap(find.text('Personal'));
    await tester.pumpAndSettle();

    expect(find.text('No hay trabajadores'), findsOneWidget);

    // Agenda
    await tester.tap(find.text('Agenda'));
    await tester.pumpAndSettle();

    expect(find.text('No hay eventos programados'), findsOneWidget);

    // Company
    await tester.tap(find.text('Empresa'));
    await tester.pumpAndSettle();

    expect(find.text('Configura tu empresa'), findsOneWidget);

    // Home
    await tester.tap(find.text('Inicio'));
    await tester.pumpAndSettle();

    expect(find.text('Panel de control'), findsOneWidget);
  });

  testWidgets('View events button opens events screen', (tester) async {
    await tester.pumpWidget(
      ProviderScope(
        overrides: [
          workersProvider.overrideWith(
            (ref) => Stream<List<Worker>>.value(const <Worker>[]),
          ),
          eventsProvider.overrideWith((ref) => Stream.value([])),
        ],
        child: const EventCrewApp(),
      ),
    );

    await tester.pumpAndSettle();

    final button = find.text('Ver eventos');

    await tester.ensureVisible(button);
    await tester.pumpAndSettle();

    await tester.tap(button);
    await tester.pumpAndSettle();

    expect(find.text('No hay eventos'), findsOneWidget);
  });
}
