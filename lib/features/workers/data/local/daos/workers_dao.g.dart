// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'workers_dao.dart';

// ignore_for_file: type=lint
mixin _$WorkersDaoMixin on DatabaseAccessor<AppDatabase> {
  $WorkersTable get workers => attachedDatabase.workers;
  WorkersDaoManager get managers => WorkersDaoManager(this);
}

class WorkersDaoManager {
  final _$WorkersDaoMixin _db;
  WorkersDaoManager(this._db);
  $$WorkersTableTableManager get workers =>
      $$WorkersTableTableManager(_db.attachedDatabase, _db.workers);
}
