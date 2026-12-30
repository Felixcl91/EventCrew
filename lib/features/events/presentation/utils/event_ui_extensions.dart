import 'package:material_ui/material_ui.dart';
import 'package:eventcrew/features/events/domain/enums/event_type.dart';
import 'package:eventcrew/features/events/domain/enums/event_status.dart';

extension EventTypeUi on EventType {
  String get label => switch (this) {
    EventType.setup => 'Montaje',
    EventType.teardown => 'Desmontaje',
    EventType.other => 'Otro',
  };

  IconData get icon => switch (this) {
    EventType.setup => Icons.build_outlined,
    EventType.teardown => Icons.handyman_outlined,
    EventType.other => Icons.event_outlined,
  };
}

extension EventStatusUi on EventStatus {
  String get label => switch (this) {
    EventStatus.pending => 'Pendiente',
    EventStatus.inProgress => 'En curso',
    EventStatus.completed => 'Completado',
    EventStatus.cancelled => 'Cancelado',
  };

  Color get color => switch (this) {
    EventStatus.pending => const Color(0xFFF59E0B),
    EventStatus.inProgress => const Color(0xFF2563EB),
    EventStatus.completed => const Color(0xFF16A34A),
    EventStatus.cancelled => const Color(0xFFDC2626),
  };

  IconData get icon => switch (this) {
    EventStatus.pending => Icons.schedule,
    EventStatus.inProgress => Icons.play_circle_outline,
    EventStatus.completed => Icons.check_circle_outline,
    EventStatus.cancelled => Icons.cancel_outlined,
  };
}
