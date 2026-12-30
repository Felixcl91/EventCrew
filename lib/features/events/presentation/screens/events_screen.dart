import 'package:material_ui/material_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:eventcrew/core/widgets/empty_state.dart';
import 'package:eventcrew/features/events/presentation/providers/event_providers.dart';
import 'package:eventcrew/features/events/presentation/widgets/event_card.dart';
import 'package:go_router/go_router.dart';

class EventsScreen extends ConsumerWidget {
  const EventsScreen({super.key});

  Future<void> _openCreateEvent(BuildContext context) async {
    final created = await context.pushNamed<bool>('event_create');

    if (!context.mounted) return;

    if (created == true) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Evento creado correctamente')),
      );
    }
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final eventsAsync = ref.watch(eventsProvider);
    final theme = Theme.of(context);

    return Scaffold(
      appBar: AppBar(title: const Text('Eventos')),
      floatingActionButton: FloatingActionButton.extended(
        onPressed: () => _openCreateEvent(context),
        icon: const Icon(Icons.add),
        label: const Text('Añadir'),
      ),
      body: eventsAsync.when(
        loading: () => const Center(child: CircularProgressIndicator()),
        error: (error, stackTrace) => EmptyState(
          icon: Icons.error_outline,
          title: 'No se pudieron cargar los eventos',
          description: 'Inténtalo de nuevo.',
          actionLabel: 'Reintentar',
          onAction: () => ref.invalidate(eventsProvider),
        ),
        data: (events) {
          if (events.isEmpty) {
            return const EmptyState(
              icon: Icons.event_outlined,
              title: 'No hay eventos',
              description:
                  'Aquí podrás organizar y consultar todos tus montajes.',
            );
          }

          return Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Padding(
                padding: const EdgeInsets.fromLTRB(16, 8, 16, 8),
                child: Text(
                  events.length == 1 ? '1 evento' : '${events.length} eventos',
                  style: theme.textTheme.bodyMedium?.copyWith(
                    color: theme.colorScheme.onSurfaceVariant,
                  ),
                ),
              ),
              Expanded(
                child: ListView.separated(
                  padding: const EdgeInsets.fromLTRB(16, 0, 16, 16),
                  itemCount: events.length,
                  separatorBuilder: (context, index) =>
                      const SizedBox(height: 8),
                  itemBuilder: (context, index) {
                    final event = events[index];

                    return EventCard(
                      key: ValueKey(event.id),
                      event: event,
                      onTap: () {
                        context.pushNamed(
                          'event_detail',
                          pathParameters: {'id': event.id.toString()},
                        );
                      },
                    );
                  },
                ),
              ),
            ],
          );
        },
      ),
    );
  }
}
