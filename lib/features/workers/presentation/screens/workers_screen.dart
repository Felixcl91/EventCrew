import 'package:material_ui/material_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:eventcrew/core/widgets/empty_state.dart';
import 'package:eventcrew/features/workers/presentation/providers/worker_providers.dart';
import 'package:eventcrew/features/workers/presentation/widgets/worker_card.dart';
import 'package:go_router/go_router.dart';
import 'package:eventcrew/features/workers/domain/entities/worker.dart';

class WorkersScreen extends ConsumerWidget {
  const WorkersScreen({super.key});

  Future<void> _openCreateWorker(BuildContext context) async {
    final created = await context.pushNamed<bool>('worker_create');

    if (!context.mounted) return;

    if (created == true) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Trabajador añadido correctamente')),
      );
    }
  }

  Future<void> _openEditWorker(BuildContext context, Worker worker) async {
    final updated = await context.pushNamed<bool>('worker_edit', extra: worker);

    if (!context.mounted) return;

    if (updated == true) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Trabajador actualizado correctamente')),
      );
    }
  }

  Future<void> _confirmDeleteWorker(
    BuildContext context,
    WidgetRef ref,
    Worker worker,
  ) async {
    if (ref.read(workerActionsProvider).isLoading) {
      return;
    }

    final confirmed = await showDialog<bool>(
      context: context,
      builder: (dialogContext) {
        return AlertDialog(
          title: const Text('Eliminar trabajador'),
          content: Text(
            '¿Estás seguro de que quieres eliminar a '
            '${worker.fullName}?\n\n'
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
        );
      },
    );

    if (!context.mounted || confirmed != true) return;

    if (ref.read(workerActionsProvider).isLoading) {
      return;
    }

    await ref.read(workerActionsProvider.notifier).deleteWorker(worker.id);

    if (!context.mounted) return;

    final result = ref.read(workerActionsProvider);

    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(
          result.hasError
              ? 'No se pudo eliminar el trabajador.'
              : 'Trabajador eliminado correctamente',
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final workersAsync = ref.watch(workersProvider);

    return Scaffold(
      appBar: AppBar(
        title: const Text(
          'Personal',
          style: TextStyle(fontWeight: FontWeight.bold),
        ),
      ),
      floatingActionButton: FloatingActionButton.extended(
        onPressed: () => _openCreateWorker(context),
        icon: const Icon(Icons.person_add_outlined),
        label: const Text('Añadir'),
      ),
      body: workersAsync.when(
        loading: () => const Center(child: CircularProgressIndicator()),
        error: (error, stackTrace) => EmptyState(
          icon: Icons.error_outline,
          title: 'No se pudieron cargar los trabajadores',
          description: 'Ha ocurrido un error. Inténtalo de nuevo.',
          actionLabel: 'Reintentar',
          onAction: () => ref.invalidate(workersProvider),
        ),
        data: (workers) {
          if (workers.isEmpty) {
            return EmptyState(
              icon: Icons.people_outline,
              title: 'No hay trabajadores',
              description:
                  'Añade trabajadores a tu directorio para '
                  'organizar tu equipo y asignarlos a tus eventos.',
              actionLabel: 'Añadir trabajador',
              onAction: () => _openCreateWorker(context),
            );
          }

          return Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Padding(
                padding: const EdgeInsets.fromLTRB(16, 8, 16, 12),
                child: Text(
                  workers.length == 1
                      ? '1 trabajador'
                      : '${workers.length} trabajadores',
                  style: Theme.of(context).textTheme.bodyMedium,
                ),
              ),
              Expanded(
                child: ListView.separated(
                  padding: const EdgeInsets.fromLTRB(16, 0, 16, 88),
                  itemCount: workers.length,
                  separatorBuilder: (context, index) =>
                      const SizedBox(height: 12),
                  itemBuilder: (context, index) {
                    final worker = workers[index];

                    return WorkerCard(
                      worker: worker,
                      onEdit: () => _openEditWorker(context, worker),
                      onDelete: () =>
                          _confirmDeleteWorker(context, ref, worker),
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
