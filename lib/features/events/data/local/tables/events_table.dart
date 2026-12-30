import 'package:drift/drift.dart';

@DataClassName('EventData')
class Events extends Table {
  IntColumn get id => integer().autoIncrement()();

  TextColumn get name => text().withLength(min: 1, max: 150)();

  TextColumn get client => text().withLength(min: 0, max: 150).nullable()();

  TextColumn get location => text().withLength(min: 1, max: 250)();

  TextColumn get type => text()();

  DateTimeColumn get startDateTime => dateTime()();

  IntColumn get durationMinutes => integer()();

  TextColumn get status => text().withDefault(const Constant('pending'))();

  TextColumn get contactName =>
      text().withLength(min: 0, max: 150).nullable()();

  TextColumn get contactPhone =>
      text().withLength(min: 0, max: 30).nullable()();

  TextColumn get notes => text().withLength(min: 0, max: 2000).nullable()();

  DateTimeColumn get createdAt => dateTime().withDefault(currentDateAndTime)();

  DateTimeColumn get updatedAt => dateTime().withDefault(currentDateAndTime)();

  @override
  List<String> get customConstraints => [
    "CHECK (type IN ('setup', 'teardown', 'other'))",
    'CHECK (duration_minutes > 0)',
    "CHECK (status IN ('pending', 'inProgress', 'completed', 'cancelled'))",
  ];
}
