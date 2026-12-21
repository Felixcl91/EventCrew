import 'package:drift/drift.dart';
import 'package:eventcrew/core/database/app_database.dart';
import 'package:eventcrew/features/workers/domain/entities/worker.dart';
import 'package:eventcrew/features/workers/domain/entities/worker_input.dart';

class WorkerMapper {
  WorkerMapper._();

  static Worker toDomain(WorkerData data) {
    return Worker(
      id: data.id,
      firstName: data.firstName,
      lastName: data.lastName,
      phone: data.phone,
      email: data.email,
      specialty: data.specialty,
      notes: data.notes,
      isActive: data.isActive,
      createdAt: data.createdAt,
      updatedAt: data.updatedAt,
    );
  }

  static WorkersCompanion toCompanion(WorkerInput input) {
    return WorkersCompanion.insert(
      firstName: input.firstName,
      lastName: input.lastName,
      phone: input.phone,
      email: Value(input.email),
      specialty: Value(input.specialty),
      notes: Value(input.notes),
      isActive: Value(input.isActive),
    );
  }

  static WorkerData toUpdatedData(WorkerData existing, WorkerInput input) {
    return WorkerData(
      id: existing.id,
      firstName: input.firstName,
      lastName: input.lastName,
      phone: input.phone,
      email: input.email,
      specialty: input.specialty,
      notes: input.notes,
      isActive: input.isActive,
      createdAt: existing.createdAt,
      updatedAt: existing.updatedAt,
    );
  }
}
