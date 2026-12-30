import 'package:material_ui/material_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:eventcrew/features/events/domain/entities/event.dart';
import 'package:eventcrew/features/events/presentation/providers/event_providers.dart';
import 'package:eventcrew/features/events/presentation/utils/event_ui_extensions.dart';
import 'package:eventcrew/features/workers/domain/entities/worker.dart';
import 'package:go_router/go_router.dart';
import 'package:eventcrew/features/events/domain/entities/event_with_workers.dart';
import 'package:eventcrew/features/events/domain/enums/event_status.dart';

class EventDetailScreen extends ConsumerWidget {
  final int eventId;

  const EventDetailScreen({super.key, required this.eventId});

  String _formatDateTime(DateTime dateTime) {
    final day = dateTime.day.toString().padLeft(2, '0');
    final month = dateTime.month.toString().padLeft(2, '0');
    final hour = dateTime.hour.toString().padLeft(2, '0');
    final minute = dateTime.minute.toString().padLeft(2, '0');

    return '$day/$month/${dateTime.year} - $hour:$minute';
  }

  String _formatDuration(int minutes) {
    final hours = minutes ~/ 60;
    final remainingMinutes = minutes % 60;

    if (hours == 0) return '$remainingMinutes min';
    if (remainingMinutes == 0) return '$hours h';

    return '$hours h $remainingMinutes min';
  }

  Future<void> _openEditEvent(
    BuildContext context,
    WidgetRef ref,
    EventWithWorkers detail,
  ) async {
    final updated = await context.pushNamed<bool>('event_edit', extra: detail);

    if (!context.mounted) return;

    if (updated == true) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Evento actualizado correctamente')),
      );
    }
  }

  Future<void> _deleteEvent(
    BuildContext context,
    WidgetRef ref,
    Event event,
  ) async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (dialogContext) => AlertDialog(
        title: const Text('Eliminar evento'),
        content: Text(
          '¿Seguro que quieres eliminar "${event.name}"?\n\n'
          'Esta acción no se puede deshacer.',
        ),
        actions: [
          TextButton(
            onPressed: () {
              Navigator.of(dialogContext).pop(false);
            },
            child: const Text('Cancelar'),
          ),
          FilledButton(
            style: FilledButton.styleFrom(
              backgroundColor: Theme.of(dialogContext).colorScheme.error,
              foregroundColor: Theme.of(dialogContext).colorScheme.onError,
            ),
            onPressed: () {
              Navigator.of(dialogContext).pop(true);
            },
            child: const Text('Eliminar'),
          ),
        ],
      ),
    );

    if (!context.mounted || confirmed != true) return;

    if (ref.read(eventActionsProvider).isLoading) return;

    await ref.read(eventActionsProvider.notifier).deleteEvent(event.id);

    if (!context.mounted) return;

    final result = ref.read(eventActionsProvider);

    if (result.hasError) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('No se pudo eliminar el evento')),
      );
      return;
    }

    final messenger = ScaffoldMessenger.of(context);

    context.pop();

    messenger.showSnackBar(
      const SnackBar(content: Text('Evento eliminado correctamente')),
    );
  }

  List<EventStatus> _availableStatuses(EventStatus status) {
    return status.allowedTransitions;
  }

  Future<void> _changeStatus(
    BuildContext context,
    WidgetRef ref,
    Event event,
  ) async {
    final statuses = _availableStatuses(event.status);

    if (statuses.isEmpty) return;

    final selectedStatus = await showDialog<EventStatus>(
      context: context,
      builder: (dialogContext) => SimpleDialog(
        title: const Text('Cambiar estado'),
        children: [
          ...statuses.map(
            (status) => SimpleDialogOption(
              onPressed: () {
                Navigator.of(dialogContext).pop(status);
              },
              child: Row(
                children: [
                  Icon(status.icon, color: status.color),
                  const SizedBox(width: 12),
                  Text(status.label),
                ],
              ),
            ),
          ),
          SimpleDialogOption(
            onPressed: () {
              Navigator.of(dialogContext).pop();
            },
            child: const Text('Volver'),
          ),
        ],
      ),
    );

    if (!context.mounted || selectedStatus == null) return;

    if (ref.read(eventActionsProvider).isLoading) return;

    await ref
        .read(eventActionsProvider.notifier)
        .changeEventStatus(event.id, selectedStatus);

    if (!context.mounted) return;

    final result = ref.read(eventActionsProvider);

    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(
          result.hasError
              ? 'No se pudo cambiar el estado'
              : 'Estado actualizado correctamente',
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final detailAsync = ref.watch(eventDetailProvider(eventId));
    final isProcessing = ref.watch(eventActionsProvider).isLoading;

    return Scaffold(
      appBar: AppBar(
        title: const Text('Detalle del evento'),
        actions: [
          if (detailAsync.hasValue &&
              !detailAsync.isLoading &&
              !detailAsync.hasError &&
              detailAsync.value != null) ...[
            IconButton(
              tooltip: 'Editar evento',
              icon: const Icon(Icons.edit_outlined),
              onPressed: isProcessing
                  ? null
                  : () {
                      _openEditEvent(context, ref, detailAsync.value!);
                    },
            ),
            IconButton(
              tooltip: 'Eliminar evento',
              icon: const Icon(Icons.delete_outline),
              onPressed: isProcessing
                  ? null
                  : () {
                      _deleteEvent(context, ref, detailAsync.value!.event);
                    },
            ),
          ],
        ],
      ),
      body: detailAsync.when(
        loading: () => const Center(child: CircularProgressIndicator()),
        error: (error, stackTrace) => Center(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              const Text('No se pudo cargar el evento'),
              const SizedBox(height: 12),
              OutlinedButton(
                onPressed: () {
                  ref.invalidate(eventDetailProvider(eventId));
                },
                child: const Text('Reintentar'),
              ),
            ],
          ),
        ),
        data: (detail) {
          if (detail == null) {
            return const Center(child: Text('Evento no encontrado'));
          }

          final event = detail.event;

          return SafeArea(
            child: ListView(
              padding: const EdgeInsets.all(16),
              children: [
                _buildHeader(context, event),
                const SizedBox(height: 16),
                if (_availableStatuses(event.status).isNotEmpty) ...[
                  OutlinedButton.icon(
                    onPressed: isProcessing
                        ? null
                        : () => _changeStatus(context, ref, event),
                    icon: const Icon(Icons.sync),
                    label: const Text('Cambiar estado'),
                  ),
                  const SizedBox(height: 16),
                ],
                _buildWorkersSection(context, detail.workers),
                const SizedBox(height: 16),
                _buildSection(
                  context,
                  title: 'Información general',
                  children: [
                    _buildInfoRow(
                      Icons.business_outlined,
                      'Cliente',
                      event.client,
                    ),
                    _buildInfoRow(
                      Icons.location_on_outlined,
                      'Ubicación',
                      event.location,
                    ),
                    _buildInfoRow(
                      event.type.icon,
                      'Tipo de evento',
                      event.type.label,
                    ),
                  ],
                ),
                const SizedBox(height: 16),
                _buildSection(
                  context,
                  title: 'Fecha y horario',
                  children: [
                    _buildInfoRow(
                      Icons.calendar_today_outlined,
                      'Inicio',
                      _formatDateTime(event.startDateTime),
                    ),
                    _buildInfoRow(
                      Icons.event_available_outlined,
                      'Finalización prevista',
                      _formatDateTime(event.endDateTime),
                    ),
                    _buildInfoRow(
                      Icons.schedule,
                      'Duración',
                      _formatDuration(event.durationMinutes),
                    ),
                  ],
                ),
                const SizedBox(height: 16),
                _buildSection(
                  context,
                  title: 'Datos de contacto',
                  children: [
                    _buildInfoRow(
                      Icons.person_outline,
                      'Nombre',
                      event.contactName,
                    ),
                    _buildInfoRow(
                      Icons.phone_outlined,
                      'Teléfono',
                      event.contactPhone,
                    ),
                  ],
                ),
                const SizedBox(height: 16),
                _buildSection(
                  context,
                  title: 'Notas',
                  children: [
                    Text(
                      event.notes?.trim().isNotEmpty == true
                          ? event.notes!
                          : 'Sin notas',
                    ),
                  ],
                ),
              ],
            ),
          );
        },
      ),
    );
  }

  Widget _buildHeader(BuildContext context, Event event) {
    final theme = Theme.of(context);

    return Card(
      child: Padding(
        padding: const EdgeInsets.all(20),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Icon(event.type.icon, size: 36, color: theme.colorScheme.primary),
            const SizedBox(height: 12),
            Text(
              event.name,
              style: theme.textTheme.headlineSmall?.copyWith(
                fontWeight: FontWeight.bold,
              ),
            ),
            const SizedBox(height: 12),
            Chip(
              avatar: Icon(
                event.status.icon,
                color: event.status.color,
                size: 18,
              ),
              label: Text(event.status.label),
              backgroundColor: event.status.color.withValues(alpha: 0.12),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildSection(
    BuildContext context, {
    required String title,
    required List<Widget> children,
  }) {
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              title,
              style: Theme.of(context).textTheme.titleMedium
                  ?.copyWith(fontWeight: FontWeight.bold),
            ),
            const SizedBox(height: 16),
            ...children,
          ],
        ),
      ),
    );
  }

  Widget _buildWorkersSection(BuildContext context, List<Worker> workers) {
    final theme = Theme.of(context);

    return _buildSection(
      context,
      title: 'Trabajadores asignados (${workers.length})',
      children: [
        if (workers.isEmpty)
          const Text('No hay trabajadores asignados')
        else
          ...workers.map(
            (worker) => ListTile(
              contentPadding: EdgeInsets.zero,
              leading: CircleAvatar(
                backgroundColor: theme.colorScheme.primaryContainer,
                child: Icon(
                  Icons.person_outline,
                  color: theme.colorScheme.onPrimaryContainer,
                ),
              ),
              title: Text(worker.fullName),
              subtitle: worker.specialty?.trim().isNotEmpty == true
                  ? Text(worker.specialty!)
                  : null,
              trailing: !worker.isActive
                  ? const Chip(label: Text('Inactivo'))
                  : null,
            ),
          ),
      ],
    );
  }

  Widget _buildInfoRow(IconData icon, String label, String? value) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 12),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Icon(icon, size: 22),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  label,
                  style: const TextStyle(fontWeight: FontWeight.w500),
                ),
                const SizedBox(height: 4),
                Text(
                  value == null || value.trim().isEmpty
                      ? 'No especificado'
                      : value,
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
