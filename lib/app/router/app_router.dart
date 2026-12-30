import 'package:go_router/go_router.dart';
import 'package:eventcrew/app/shell/main_shell.dart';
import 'package:eventcrew/features/home/presentation/screens/home_screen.dart';
import 'package:eventcrew/features/events/presentation/screens/events_screen.dart';
import 'package:eventcrew/features/workers/presentation/screens/workers_screen.dart';
import 'package:eventcrew/features/agenda/presentation/screens/agenda_screen.dart';
import 'package:eventcrew/features/company/presentation/screens/company_screen.dart';
import 'package:eventcrew/features/workers/presentation/screens/worker_form_screen.dart';
import 'package:eventcrew/features/workers/domain/entities/worker.dart';
import 'package:material_ui/material_ui.dart';
import 'package:eventcrew/features/events/presentation/screens/event_form_screen.dart';
import 'package:eventcrew/features/events/presentation/screens/event_detail_screen.dart';
import 'package:eventcrew/features/events/domain/entities/event_with_workers.dart';

class AppRouter {
  AppRouter._();

  static final GoRouter router = GoRouter(
    initialLocation: '/',
    routes: [
      StatefulShellRoute.indexedStack(
        builder: (context, state, navigationShell) {
          return MainShell(navigationShell: navigationShell);
        },
        branches: [
          StatefulShellBranch(
            routes: [
              GoRoute(
                path: '/',
                name: 'home',
                builder: (context, state) => const HomeScreen(),
              ),
            ],
          ),
          StatefulShellBranch(
            routes: [
              GoRoute(
                path: '/events',
                name: 'events',
                builder: (context, state) => const EventsScreen(),
              ),
            ],
          ),
          StatefulShellBranch(
            routes: [
              GoRoute(
                path: '/workers',
                name: 'workers',
                builder: (context, state) => const WorkersScreen(),
              ),
            ],
          ),
          StatefulShellBranch(
            routes: [
              GoRoute(
                path: '/agenda',
                name: 'agenda',
                builder: (context, state) => const AgendaScreen(),
              ),
            ],
          ),
          StatefulShellBranch(
            routes: [
              GoRoute(
                path: '/company',
                name: 'company',
                builder: (context, state) => const CompanyScreen(),
              ),
            ],
          ),
        ],
      ),
      GoRoute(
        path: '/workers/new',
        name: 'worker_create',
        builder: (context, state) => const WorkerFormScreen(),
      ),
      GoRoute(
        path: '/workers/edit',
        name: 'worker_edit',
        builder: (context, state) {
          final worker = state.extra;

          if (worker is! Worker) {
            return const Scaffold(
              body: Center(child: Text('Trabajador no disponible')),
            );
          }

          return WorkerFormScreen(worker: worker);
        },
      ),
      GoRoute(
        path: '/events/new',
        name: 'event_create',
        builder: (context, state) => const EventFormScreen(),
      ),

      GoRoute(
        path: '/events/edit',
        name: 'event_edit',
        builder: (context, state) {
          final detail = state.extra;

          if (detail is! EventWithWorkers) {
            return Scaffold(
              appBar: AppBar(title: const Text('Editar evento')),
              body: const Center(child: Text('Evento no disponible')),
            );
          }

          return EventFormScreen(
            event: detail.event,
            initialWorkerIds: detail.workers
                .map((worker) => worker.id)
                .toList(),
          );
        },
      ),

      GoRoute(
        path: '/events/:id',
        name: 'event_detail',
        builder: (context, state) {
          final eventId = int.tryParse(state.pathParameters['id'] ?? '');

          if (eventId == null || eventId <= 0) {
            return Scaffold(
              appBar: AppBar(title: const Text('Detalle del evento')),
              body: const Center(child: Text('Evento no válido')),
            );
          }

          return EventDetailScreen(eventId: eventId);
        },
      ),
    ],
  );
}
