import 'package:material_ui/material_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:eventcrew/core/utils/form_validators.dart';
import 'package:eventcrew/features/events/domain/entities/event.dart';
import 'package:eventcrew/features/events/domain/enums/event_type.dart';
import 'package:eventcrew/features/events/presentation/utils/event_ui_extensions.dart';
import 'package:go_router/go_router.dart';
import 'package:eventcrew/features/events/domain/entities/event_input.dart';
import 'package:eventcrew/features/events/domain/enums/event_status.dart';
import 'package:eventcrew/features/events/presentation/providers/event_providers.dart';
import 'package:eventcrew/features/events/presentation/widgets/worker_selector_dialog.dart';

class EventFormScreen extends ConsumerStatefulWidget {
  final Event? event;
  final List<int> initialWorkerIds;

  const EventFormScreen({
    super.key,
    this.event,
    this.initialWorkerIds = const [],
  });

  @override
  ConsumerState<EventFormScreen> createState() => _EventFormScreenState();
}

class _EventFormScreenState extends ConsumerState<EventFormScreen> {
  final _formKey = GlobalKey<FormState>();

  late final TextEditingController _nameController;
  late final TextEditingController _clientController;
  late final TextEditingController _locationController;
  late final TextEditingController _durationController;
  late final TextEditingController _contactNameController;
  late final TextEditingController _contactPhoneController;
  late final TextEditingController _notesController;

  late EventType _selectedType;
  late DateTime _selectedDate;
  late TimeOfDay _selectedTime;
  late List<int> _selectedWorkerIds;

  bool get _isEditing => widget.event != null;

  @override
  void initState() {
    super.initState();

    _selectedWorkerIds = widget.initialWorkerIds.toList();

    final event = widget.event;

    _nameController = TextEditingController(text: event?.name ?? '');

    _clientController = TextEditingController(text: event?.client ?? '');

    _locationController = TextEditingController(text: event?.location ?? '');

    _durationController = TextEditingController(
      text: (event?.durationMinutes ?? 60).toString(),
    );

    _contactNameController = TextEditingController(
      text: event?.contactName ?? '',
    );

    _contactPhoneController = TextEditingController(
      text: event?.contactPhone ?? '',
    );

    _notesController = TextEditingController(text: event?.notes ?? '');

    _selectedType = event?.type ?? EventType.setup;

    final startDateTime = event?.startDateTime ?? DateTime.now();

    _selectedDate = DateTime(
      startDateTime.year,
      startDateTime.month,
      startDateTime.day,
    );

    _selectedTime = TimeOfDay.fromDateTime(startDateTime);
  }

  @override
  void dispose() {
    _nameController.dispose();
    _clientController.dispose();
    _locationController.dispose();
    _durationController.dispose();
    _contactNameController.dispose();
    _contactPhoneController.dispose();
    _notesController.dispose();

    super.dispose();
  }

  DateTime get _startDateTime {
    return DateTime(
      _selectedDate.year,
      _selectedDate.month,
      _selectedDate.day,
      _selectedTime.hour,
      _selectedTime.minute,
    );
  }

  DateTime? get _endDateTime {
    final duration = int.tryParse(_durationController.text.trim());

    if (duration == null || duration <= 0) {
      return null;
    }

    try {
      return _startDateTime.add(Duration(minutes: duration));
    } on ArgumentError {
      return null;
    }
  }

  String _formatDate(DateTime date) {
    final day = date.day.toString().padLeft(2, '0');
    final month = date.month.toString().padLeft(2, '0');

    return '$day/$month/${date.year}';
  }

  String _formatTime(TimeOfDay time) {
    final hour = time.hour.toString().padLeft(2, '0');
    final minute = time.minute.toString().padLeft(2, '0');

    return '$hour:$minute';
  }

  Future<void> _selectDate() async {
    final selected = await showDatePicker(
      context: context,
      initialDate: _selectedDate,
      firstDate: DateTime(
        _selectedDate.year < 1900 ? _selectedDate.year : 1900,
      ),
      lastDate: DateTime(
        _selectedDate.year > 2100 ? _selectedDate.year : 2100,
        12,
        31,
      ),
    );

    if (!mounted || selected == null) return;

    setState(() {
      _selectedDate = selected;
    });
  }

  Future<void> _selectTime() async {
    final selected = await showTimePicker(
      context: context,
      initialTime: _selectedTime,
      builder: (context, child) {
        return MediaQuery(
          data: MediaQuery.of(context).copyWith(alwaysUse24HourFormat: true),
          child: child!,
        );
      },
    );

    if (!mounted || selected == null) return;

    setState(() {
      _selectedTime = selected;
    });
  }

  Future<void> _selectWorkers() async {
    final selectedIds = await showDialog<List<int>>(
      context: context,
      builder: (context) =>
          WorkerSelectorDialog(selectedWorkerIds: _selectedWorkerIds),
    );

    if (!mounted || selectedIds == null) return;

    setState(() {
      _selectedWorkerIds = selectedIds;
    });
  }

  String? _optionalText(String value) {
    final text = value.trim();
    return text.isEmpty ? null : text;
  }

  Future<void> _submit() async {
    if (ref.read(eventActionsProvider).isLoading) {
      return;
    }

    if (!_formKey.currentState!.validate()) {
      return;
    }

    if (_endDateTime == null) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Introduce una duración válida')),
      );
      return;
    }

    FocusScope.of(context).unfocus();

    final input = EventInput(
      name: _nameController.text.trim(),
      client: _optionalText(_clientController.text),
      location: _locationController.text.trim(),
      type: _selectedType,
      startDateTime: _startDateTime,
      durationMinutes: int.parse(_durationController.text.trim()),
      status: widget.event?.status ?? EventStatus.pending,
      contactName: _optionalText(_contactNameController.text),
      contactPhone: _optionalText(_contactPhoneController.text),
      notes: _optionalText(_notesController.text),
    );

    final actions = ref.read(eventActionsProvider.notifier);

    if (_isEditing) {
      await actions.updateEvent(
        widget.event!.id,
        input,
        _selectedWorkerIds.toList(),
      );
    } else {
      await actions.createEvent(input, _selectedWorkerIds.toList());
    }

    if (!mounted) return;

    final result = ref.read(eventActionsProvider);

    if (result.hasError) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('No se pudo guardar el evento')),
      );
      return;
    }

    context.pop(true);
  }

  Widget _buildWorkerSelector(bool isSaving) {
    final count = _selectedWorkerIds.length;

    final description = switch (count) {
      0 => 'Ningún trabajador seleccionado',
      1 => '1 trabajador seleccionado',
      _ => '$count trabajadores seleccionados',
    };

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        _buildSectionTitle('Trabajadores asignados'),
        const SizedBox(height: 12),
        Text(description),
        const SizedBox(height: 8),
        SizedBox(
          width: double.infinity,
          child: OutlinedButton.icon(
            onPressed: isSaving ? null : _selectWorkers,
            icon: const Icon(Icons.group_outlined),
            label: Text(
              count == 0 ? 'Seleccionar trabajadores' : 'Modificar selección',
            ),
          ),
        ),
      ],
    );
  }

  @override
  Widget build(BuildContext context) {
    final actionsState = ref.watch(eventActionsProvider);
    final isSaving = actionsState.isLoading;

    return PopScope(
      canPop: !isSaving,
      child: Scaffold(
        appBar: AppBar(
          title: Text(_isEditing ? 'Editar evento' : 'Nuevo evento'),
          automaticallyImplyLeading: !isSaving,
        ),
        body: SafeArea(
          child: Form(
            key: _formKey,
            autovalidateMode: AutovalidateMode.onUserInteraction,
            child: ListView(
              padding: const EdgeInsets.all(16),
              children: [
                _buildSectionTitle('Información general'),
                const SizedBox(height: 16),
                TextFormField(
                  enabled: !isSaving,
                  controller: _nameController,
                  decoration: const InputDecoration(
                    labelText: 'Nombre del evento *',
                    prefixIcon: Icon(Icons.event_outlined),
                  ),
                  textCapitalization: TextCapitalization.sentences,
                  textInputAction: TextInputAction.next,
                  validator: (value) =>
                      FormValidators.required(value, maxLength: 150),
                ),
                const SizedBox(height: 16),
                TextFormField(
                  enabled: !isSaving,
                  controller: _clientController,
                  decoration: const InputDecoration(
                    labelText: 'Cliente',
                    prefixIcon: Icon(Icons.business_outlined),
                  ),
                  textCapitalization: TextCapitalization.words,
                  textInputAction: TextInputAction.next,
                  validator: (value) =>
                      FormValidators.optionalMaxLength(value, maxLength: 150),
                ),
                const SizedBox(height: 16),
                TextFormField(
                  enabled: !isSaving,
                  controller: _locationController,
                  decoration: const InputDecoration(
                    labelText: 'Ubicación *',
                    prefixIcon: Icon(Icons.location_on_outlined),
                  ),
                  textCapitalization: TextCapitalization.sentences,
                  textInputAction: TextInputAction.next,
                  validator: (value) =>
                      FormValidators.required(value, maxLength: 250),
                ),
                const SizedBox(height: 16),
                DropdownButtonFormField<EventType>(
                  initialValue: _selectedType,
                  decoration: const InputDecoration(
                    labelText: 'Tipo de evento',
                    prefixIcon: Icon(Icons.category_outlined),
                  ),
                  items: EventType.values.map((type) {
                    return DropdownMenuItem(
                      value: type,
                      child: Text(type.label),
                    );
                  }).toList(),
                  onChanged: isSaving
                      ? null
                      : (value) {
                          if (value != null) {
                            setState(() {
                              _selectedType = value;
                            });
                          }
                        },
                ),
                const SizedBox(height: 24),
                _buildSectionTitle('Fecha y horario'),
                const SizedBox(height: 16),
                OutlinedButton(
                  onPressed: isSaving ? null : _selectDate,
                  child: Padding(
                    padding: const EdgeInsets.symmetric(vertical: 14),
                    child: Row(
                      children: [
                        const Icon(Icons.calendar_today_outlined),
                        const SizedBox(width: 12),
                        Expanded(
                          child: Text('Fecha: ${_formatDate(_selectedDate)}'),
                        ),
                        const Icon(Icons.arrow_drop_down),
                      ],
                    ),
                  ),
                ),
                const SizedBox(height: 16),
                OutlinedButton(
                  onPressed: isSaving ? null : _selectTime,
                  child: Padding(
                    padding: const EdgeInsets.symmetric(vertical: 14),
                    child: Row(
                      children: [
                        const Icon(Icons.schedule),
                        const SizedBox(width: 12),
                        Expanded(
                          child: Text(
                            'Hora de inicio: ${_formatTime(_selectedTime)}',
                          ),
                        ),
                        const Icon(Icons.arrow_drop_down),
                      ],
                    ),
                  ),
                ),
                const SizedBox(height: 16),
                TextFormField(
                  enabled: !isSaving,
                  controller: _durationController,
                  decoration: const InputDecoration(
                    labelText: 'Duración en minutos *',
                    prefixIcon: Icon(Icons.timer_outlined),
                    suffixText: 'min',
                  ),
                  keyboardType: TextInputType.number,
                  textInputAction: TextInputAction.next,
                  validator: FormValidators.positiveInteger,
                  onChanged: (_) => setState(() {}),
                ),
                const SizedBox(height: 12),
                _buildEndDateTimePreview(),
                const SizedBox(height: 24),
                _buildWorkerSelector(isSaving),
                const SizedBox(height: 24),
                _buildSectionTitle('Datos de contacto'),
                const SizedBox(height: 16),
                TextFormField(
                  enabled: !isSaving,
                  controller: _contactNameController,
                  decoration: const InputDecoration(
                    labelText: 'Nombre de contacto',
                    prefixIcon: Icon(Icons.person_outline),
                  ),
                  textCapitalization: TextCapitalization.words,
                  textInputAction: TextInputAction.next,
                  validator: (value) =>
                      FormValidators.optionalMaxLength(value, maxLength: 150),
                ),
                const SizedBox(height: 16),
                TextFormField(
                  enabled: !isSaving,
                  controller: _contactPhoneController,
                  decoration: const InputDecoration(
                    labelText: 'Teléfono de contacto',
                    prefixIcon: Icon(Icons.phone_outlined),
                  ),
                  keyboardType: TextInputType.phone,
                  textInputAction: TextInputAction.next,
                  validator: FormValidators.optionalPhone,
                ),
                const SizedBox(height: 24),
                _buildSectionTitle('Información adicional'),
                const SizedBox(height: 16),
                TextFormField(
                  enabled: !isSaving,
                  controller: _notesController,
                  decoration: const InputDecoration(
                    labelText: 'Notas',
                    prefixIcon: Icon(Icons.notes_outlined),
                    alignLabelWithHint: true,
                  ),
                  textCapitalization: TextCapitalization.sentences,
                  minLines: 3,
                  maxLines: 5,
                  validator: (value) =>
                      FormValidators.optionalMaxLength(value, maxLength: 2000),
                ),
                const SizedBox(height: 24),
                const Text('* Campos obligatorios'),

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
                        : 'Guardar evento',
                  ),
                ),
                const SizedBox(height: 16),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildSectionTitle(String title) {
    return Text(
      title,
      style: Theme.of(context).textTheme.titleMedium
          ?.copyWith(fontWeight: FontWeight.bold),
    );
  }

  Widget _buildEndDateTimePreview() {
    final end = _endDateTime;

    if (end == null) {
      return const SizedBox.shrink();
    }

    final theme = Theme.of(context);
    final colorScheme = theme.colorScheme;

    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: colorScheme.primary.withValues(alpha: 0.08),
        borderRadius: BorderRadius.circular(12),
      ),
      child: Row(
        children: [
          Icon(Icons.event_available_outlined, color: colorScheme.primary),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'Finalización prevista',
                  style: theme.textTheme.labelMedium,
                ),
                const SizedBox(height: 4),
                Text(
                  '${_formatDate(end)} - '
                  '${_formatTime(TimeOfDay.fromDateTime(end))}',
                  style: theme.textTheme.titleSmall?.copyWith(
                    fontWeight: FontWeight.bold,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
