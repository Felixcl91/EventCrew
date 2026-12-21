import 'package:drift/drift.dart';

@DataClassName('WorkerData')
class Workers extends Table {
  IntColumn get id => integer().autoIncrement()();

  TextColumn get firstName => text().withLength(min: 1, max: 100)();

  TextColumn get lastName => text().withLength(min: 1, max: 150)();

  TextColumn get phone => text().withLength(min: 1, max: 30)();

  TextColumn get email => text().nullable()();

  TextColumn get specialty => text().nullable()();

  TextColumn get notes => text().nullable()();

  BoolColumn get isActive => boolean().withDefault(const Constant(true))();

  DateTimeColumn get createdAt => dateTime().withDefault(currentDateAndTime)();

  DateTimeColumn get updatedAt => dateTime().withDefault(currentDateAndTime)();
}
