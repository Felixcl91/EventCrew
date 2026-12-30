// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'events_dao.dart';

// ignore_for_file: type=lint
mixin _$EventsDaoMixin on DatabaseAccessor<AppDatabase> {
  $EventsTable get events => attachedDatabase.events;
  $WorkersTable get workers => attachedDatabase.workers;
  $EventWorkersTable get eventWorkers => attachedDatabase.eventWorkers;
  EventsDaoManager get managers => EventsDaoManager(this);
}

class EventsDaoManager {
  final _$EventsDaoMixin _db;
  EventsDaoManager(this._db);
  $$EventsTableTableManager get events =>
      $$EventsTableTableManager(_db.attachedDatabase, _db.events);
  $$WorkersTableTableManager get workers =>
      $$WorkersTableTableManager(_db.attachedDatabase, _db.workers);
  $$EventWorkersTableTableManager get eventWorkers =>
      $$EventWorkersTableTableManager(_db.attachedDatabase, _db.eventWorkers);
}
