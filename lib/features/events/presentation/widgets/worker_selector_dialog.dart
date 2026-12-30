import 'package:material_ui/material_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:eventcrew/features/workers/presentation/providers/worker_providers.dart';

class WorkerSelectorDialog extends ConsumerStatefulWidget {
  final List<int> selectedWorkerIds;

  const WorkerSelectorDialog({super.key, required this.selectedWorkerIds});

  @override
  ConsumerState<WorkerSelectorDialog> createState() =>
      _WorkerSelectorDialogState();
}

class _WorkerSelectorDialogState extends ConsumerState<WorkerSelectorDialog> {
  late final Set<int> _selectedIds;
  late final Set<int> _initialSelectedIds;
  String _searchQuery = '';

  @override
  void initState() {
    super.initState();

    _initialSelectedIds = widget.selectedWorkerIds.toSet();
    _selectedIds = widget.selectedWorkerIds.toSet();
  }

  @override
  Widget build(BuildContext context) {
    final workersAsync = ref.watch(workersProvider);

    return AlertDialog(
      title: const Text('Seleccionar trabajadores'),
      content: SizedBox(
        width: double.maxFinite,
        height: 360,
        child: workersAsync.when(
          loading: () => const Center(child: CircularProgressIndicator()),
          error: (error, stackTrace) => Center(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                const Icon(Icons.error_outline, size: 40),
                const SizedBox(height: 12),
                const Text(
                  'No se pudieron cargar los trabajadores',
                  textAlign: TextAlign.center,
                ),
                TextButton(
                  onPressed: () {
                    ref.invalidate(workersProvider);
                  },
                  child: const Text('Reintentar'),
                ),
              ],
            ),
          ),
          data: (workers) {
            final availableWorkers = workers.where((worker) {
              return worker.isActive || _initialSelectedIds.contains(worker.id);
            }).toList();

            final query = _searchQuery.trim().toLowerCase();

            final filteredWorkers = availableWorkers.where((worker) {
              final fullName = worker.fullName.toLowerCase();
              final specialty = worker.specialty?.toLowerCase() ?? '';

              return fullName.contains(query) || specialty.contains(query);
            }).toList();

            if (availableWorkers.isEmpty) {
              return const Center(
                child: Text(
                  'No hay trabajadores disponibles',
                  textAlign: TextAlign.center,
                ),
              );
            }

            return Column(
              children: [
                TextField(
                  decoration: const InputDecoration(
                    hintText: 'Buscar trabajadores',
                    prefixIcon: Icon(Icons.search),
                  ),
                  onChanged: (value) {
                    setState(() {
                      _searchQuery = value;
                    });
                  },
                ),
                const SizedBox(height: 12),
                Expanded(
                  child: filteredWorkers.isEmpty
                      ? const Center(
                          child: Text(
                            'No se encontraron trabajadores',
                            textAlign: TextAlign.center,
                          ),
                        )
                      : ListView.separated(
                          itemCount: filteredWorkers.length,
                          separatorBuilder: (context, index) =>
                              const Divider(height: 1),
                          itemBuilder: (context, index) {
                            final worker = filteredWorkers[index];
                            final isSelected = _selectedIds.contains(worker.id);

                            final canSelect = worker.isActive || isSelected;

                            return CheckboxListTile(
                              contentPadding: EdgeInsets.zero,
                              title: Text(worker.fullName),
                              subtitle: !worker.isActive
                                  ? const Text('Trabajador inactivo')
                                  : worker.specialty != null &&
                                        worker.specialty!.trim().isNotEmpty
                                  ? Text(worker.specialty!)
                                  : null,
                              value: isSelected,
                              controlAffinity: ListTileControlAffinity.leading,
                              onChanged: canSelect
                                  ? (value) {
                                      setState(() {
                                        if (value == true) {
                                          _selectedIds.add(worker.id);
                                        } else {
                                          _selectedIds.remove(worker.id);
                                        }
                                      });
                                    }
                                  : null,
                            );
                          },
                        ),
                ),
              ],
            );
          },
        ),
      ),
      actions: [
        TextButton(
          onPressed: () => Navigator.of(context).pop(),
          child: const Text('Cancelar'),
        ),
        FilledButton(
          onPressed:
              workersAsync.hasValue &&
                  !workersAsync.isLoading &&
                  !workersAsync.hasError
              ? () {
                  Navigator.of(context).pop(_selectedIds.toList());
                }
              : null,
          child: Text('Confirmar (${_selectedIds.length})'),
        ),
      ],
    );
  }
}
