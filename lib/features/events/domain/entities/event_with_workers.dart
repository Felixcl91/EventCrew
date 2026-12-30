import 'package:eventcrew/features/events/domain/entities/event.dart';
import 'package:eventcrew/features/workers/domain/entities/worker.dart';

class EventWithWorkers {
  final Event event;
  final List<Worker> workers;

  EventWithWorkers({required this.event, required List<Worker> workers})
    : workers = List<Worker>.unmodifiable(workers);

  int get workerCount => workers.length;

  bool get hasWorkers => workers.isNotEmpty;
}
