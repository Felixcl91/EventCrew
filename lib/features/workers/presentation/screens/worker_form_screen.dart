import 'package:material_ui/material_ui.dart';
import 'package:eventcrew/features/workers/domain/entities/worker_input.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:eventcrew/features/workers/presentation/providers/worker_providers.dart';
import 'package:eventcrew/features/workers/domain/entities/worker.dart';
import 'package:eventcrew/core/utils/form_validators.dart';

class WorkerFormScreen extends ConsumerStatefulWidget {
  final Worker? worker;

  const WorkerFormScreen({super.key, this.worker});

  @override
  ConsumerState<WorkerFormScreen> createState() => _WorkerFormScreenState();
}

class _WorkerFormScreenState extends ConsumerState<WorkerFormScreen> {
  final _formKey = GlobalKey<FormState>();

  final _firstNameController = TextEditingController();
  final _lastNameController = TextEditingController();
  final _phoneController = TextEditingController();
  final _emailController = TextEditingController();
  final _specialtyController = TextEditingController();
  final _notesController = TextEditingController();

  bool _isActive = true;

  bool get _isEditing => widget.worker != null;

  @override
  void initState() {
    super.initState();

    final worker = widget.worker;

    if (worker != null) {
      _firstNameController.text = worker.firstName;
      _lastNameController.text = worker.lastName;
      _phoneController.text = worker.phone;
      _emailController.text = worker.email ?? '';
      _specialtyController.text = worker.specialty ?? '';
      _notesController.text = worker.notes ?? '';
      _isActive = worker.isActive;
    }
  }

  @override
  void dispose() {
    _firstNameController.dispose();
    _lastNameController.dispose();
    _phoneController.dispose();
    _emailController.dispose();
    _specialtyController.dispose();
    _notesController.dispose();

    super.dispose();
  }

  String? _optionalValue(TextEditingController controller) {
    final value = controller.text.trim();

    return value.isEmpty ? null : value;
  }

  Future<void> _submit() async {
    if (ref.read(workerActionsProvider).isLoading) {
      return;
    }

    if (!_formKey.currentState!.validate()) {
      return;
    }

    FocusScope.of(context).unfocus();

    final input = WorkerInput(
      firstName: _firstNameController.text.trim(),
      lastName: _lastNameController.text.trim(),
      phone: _phoneController.text.trim(),
      email: _optionalValue(_emailController),
      specialty: _optionalValue(_specialtyController),
      notes: _optionalValue(_notesController),
      isActive: _isActive,
    );

    final actions = ref.read(workerActionsProvider.notifier);
    final worker = widget.worker;

    if (worker != null) {
      await actions.updateWorker(worker.id, input);
    } else {
      await actions.createWorker(input);
    }

    if (!mounted) return;

    final result = ref.read(workerActionsProvider);

    if (result.hasError) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(
            _isEditing
                ? 'No se pudieron guardar los cambios.'
                : 'No se pudo guardar el trabajador.',
          ),
        ),
      );

      return;
    }

    context.pop(true);
  }

  @override
  Widget build(BuildContext context) {
    final isSaving = ref.watch(workerActionsProvider).isLoading;
    final theme = Theme.of(context);
    final colorScheme = theme.colorScheme;

    return PopScope(
      canPop: !isSaving,
      child: Scaffold(
        appBar: AppBar(
          title: Text(
            _isEditing ? 'Editar trabajador' : 'Nuevo trabajador',
            style: const TextStyle(fontWeight: FontWeight.bold),
          ),
        ),
        body: SafeArea(
          child: Form(
            key: _formKey,
            autovalidateMode: AutovalidateMode.onUserInteraction,
            child: SingleChildScrollView(
              padding: const EdgeInsets.all(16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  Center(
                    child: CircleAvatar(
                      radius: 36,
                      backgroundColor: colorScheme.primary.withValues(
                        alpha: 0.12,
                      ),
                      foregroundColor: colorScheme.primary,
                      child: Icon(
                        _isEditing
                            ? Icons.edit_outlined
                            : Icons.person_add_outlined,
                        size: 36,
                      ),
                    ),
                  ),
                  const SizedBox(height: 16),
                  const SizedBox(height: 16),
                  Text(
                    'Datos del trabajador',
                    textAlign: TextAlign.center,
                    style: theme.textTheme.titleLarge?.copyWith(
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                  const SizedBox(height: 8),
                  Text(
                    _isEditing
                        ? 'Actualiza los datos de tu trabajador.'
                        : 'Añade un nuevo miembro a tu equipo.',
                    textAlign: TextAlign.center,
                    style: theme.textTheme.bodyMedium,
                  ),
                  const SizedBox(height: 24),
                  TextFormField(
                    enabled: !isSaving,
                    controller: _firstNameController,
                    textCapitalization: TextCapitalization.words,
                    textInputAction: TextInputAction.next,
                    maxLength: 100,
                    decoration: const InputDecoration(
                      labelText: 'Nombre *',
                      prefixIcon: Icon(Icons.person_outline),
                      counterText: '',
                    ),
                    validator: (value) =>
                        FormValidators.required(value, maxLength: 100),
                  ),
                  const SizedBox(height: 16),
                  TextFormField(
                    enabled: !isSaving,
                    controller: _lastNameController,
                    textCapitalization: TextCapitalization.words,
                    textInputAction: TextInputAction.next,
                    maxLength: 150,
                    decoration: const InputDecoration(
                      labelText: 'Apellidos *',
                      prefixIcon: Icon(Icons.person_outline),
                      counterText: '',
                    ),
                    validator: (value) =>
                        FormValidators.required(value, maxLength: 150),
                  ),
                  const SizedBox(height: 16),
                  TextFormField(
                    enabled: !isSaving,
                    controller: _phoneController,
                    keyboardType: TextInputType.phone,
                    textInputAction: TextInputAction.next,
                    maxLength: 30,
                    decoration: const InputDecoration(
                      labelText: 'Teléfono *',
                      prefixIcon: Icon(Icons.phone_outlined),
                      counterText: '',
                    ),
                    validator: FormValidators.phone,
                  ),
                  const SizedBox(height: 16),
                  TextFormField(
                    enabled: !isSaving,
                    controller: _emailController,
                    keyboardType: TextInputType.emailAddress,
                    textInputAction: TextInputAction.next,
                    decoration: const InputDecoration(
                      labelText: 'Correo electrónico',
                      prefixIcon: Icon(Icons.email_outlined),
                    ),
                    validator: FormValidators.email,
                  ),
                  const SizedBox(height: 16),
                  TextFormField(
                    enabled: !isSaving,
                    controller: _specialtyController,
                    textCapitalization: TextCapitalization.sentences,
                    textInputAction: TextInputAction.next,
                    decoration: const InputDecoration(
                      labelText: 'Especialidad',
                      prefixIcon: Icon(Icons.work_outline),
                      counterText: '',
                    ),
                    maxLength: 100,
                    validator: (value) =>
                        FormValidators.optionalMaxLength(value, maxLength: 100),
                  ),
                  const SizedBox(height: 16),
                  TextFormField(
                    enabled: !isSaving,
                    controller: _notesController,
                    textCapitalization: TextCapitalization.sentences,
                    maxLines: 3,
                    decoration: const InputDecoration(
                      labelText: 'Observaciones',
                      alignLabelWithHint: true,
                    ),
                    maxLength: 1000,
                    validator: (value) => FormValidators.optionalMaxLength(
                      value,
                      maxLength: 1000,
                    ),
                  ),
                  const SizedBox(height: 16),
                  SwitchListTile(
                    contentPadding: EdgeInsets.zero,
                    title: const Text('Trabajador activo'),
                    subtitle: const Text('Disponible para asignar a eventos'),
                    value: _isActive,
                    onChanged: isSaving
                        ? null
                        : (value) {
                            setState(() {
                              _isActive = value;
                            });
                          },
                  ),
                  const SizedBox(height: 24),
                  FilledButton.icon(
                    onPressed: isSaving ? null : _submit,
                    icon: isSaving
                        ? const SizedBox(
                            width: 20,
                            height: 20,
                            child: CircularProgressIndicator(strokeWidth: 2),
                          )
                        : const Icon(Icons.save_outlined),
                    label: Text(
                      isSaving
                          ? 'Guardando...'
                          : _isEditing
                          ? 'Guardar cambios'
                          : 'Guardar trabajador',
                    ),
                  ),
                  const SizedBox(height: 12),
                  Text(
                    '* Campos obligatorios',
                    style: theme.textTheme.bodySmall,
                  ),
                ],
              ), // Column
            ), // SingleChildScrollView
          ), // Form
        ), // SafeArea
      ), // Scaffold
    ); // PopScope
  }
}
