import 'package:flutter_test/flutter_test.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:eventcrew/app/app.dart';
import 'package:eventcrew/app/router/app_router.dart';

void main() {
  setUp(() {
    AppRouter.router.go('/');
  });

  testWidgets('Home screen displays welcome message', (tester) async {
    await tester.pumpWidget(
      const ProviderScope(
        child: EventCrewApp(),
      ),
    );

    await tester.pumpAndSettle();

    expect(find.text('EventCrew'), findsOneWidget);
    expect(find.text('Bienvenido a EventCrew'), findsOneWidget);
  });

  testWidgets('Navigation between main screens works', (tester) async {
    await tester.pumpWidget(
      const ProviderScope(
        child: EventCrewApp(),
      ),
    );

    await tester.pumpAndSettle();

    // Events
    await tester.tap(find.text('Eventos'));
    await tester.pumpAndSettle();

    expect(find.text('Listado de eventos'), findsOneWidget);

    // Workers
    await tester.tap(find.text('Personal'));
    await tester.pumpAndSettle();

    expect(find.text('Directorio de trabajadores'), findsOneWidget);

    // Agenda
    await tester.tap(find.text('Agenda'));
    await tester.pumpAndSettle();

    expect(find.text('Calendario de eventos'), findsOneWidget);

    // Company
    await tester.tap(find.text('Empresa'));
    await tester.pumpAndSettle();

    expect(find.text('Perfil de empresa'), findsOneWidget);

    // Home
    await tester.tap(find.text('Inicio'));
    await tester.pumpAndSettle();

    expect(find.text('Bienvenido a EventCrew'), findsOneWidget);
  });
}
