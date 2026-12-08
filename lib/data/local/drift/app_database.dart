import 'dart:io';

import 'package:drift/drift.dart';
import 'package:drift/native.dart';
import 'package:path_provider/path_provider.dart';

part 'app_database.g.dart';

/// Drift table mirroring the local category record.
class Categories extends Table {
  /// Local auto-increment id.
  IntColumn get id => integer().autoIncrement()();

  /// Id assigned by the server (null until the first successful push).
  IntColumn get serverId => integer().nullable()();

  TextColumn get name => text()();

  /// Last name known to the server (used for rollback on 4xx).
  TextColumn get syncedName => text().nullable()();

  DateTimeColumn get createAt => dateTime().nullable()();

  /// Stored as the [SyncStatus] enum name.
  TextColumn get syncStatus =>
      text().withDefault(const Constant('synced'))();
}

LazyDatabase _openConnection() {
  return LazyDatabase(() async {
    final dbFolder = await getApplicationDocumentsDirectory();
    final file = File('${dbFolder.path}/ejary.sqlite');
    return NativeDatabase.createInBackground(file);
  });
}

@DriftDatabase(tables: [Categories])
class AppDatabase extends _$AppDatabase {
  AppDatabase() : super(_openConnection());

  @override
  int get schemaVersion => 1;
}
