import 'package:sqflite/sqflite.dart';

import '../domain/shell_engine.dart';

class WorkspaceRepository {
  final Database db;
  WorkspaceRepository._(this.db);

  static Future<WorkspaceRepository> open({
    DatabaseFactory? factory,
    String? path,
  }) async {
    final f = factory ?? databaseFactory;
    final db = await f.openDatabase(
      path ?? '${await f.getDatabasesPath()}/to-go.db',
      options: OpenDatabaseOptions(
        version: 1,
        onCreate: (db, _) => db.execute(
          'CREATE TABLE snapshots (space TEXT PRIMARY KEY,current TEXT NOT NULL,previous TEXT)',
        ),
      ),
    );
    return WorkspaceRepository._(db);
  }

  Future<Workspace> read(String space, {Workspace Function()? seed}) async {
    final rows = await db.query(
      'snapshots',
      where: 'space=?',
      whereArgs: [space],
    );
    if (rows.isEmpty) return seed?.call() ?? Workspace.fresh();
    for (final key in ['current', 'previous']) {
      final value = rows.single[key];
      if (value is String) {
        try {
          return Workspace.decode(value);
        } catch (_) {
          continue;
        }
      }
    }
    throw const FormatException('Snapshot tidak dapat dipulihkan.');
  }

  Future<void> save(String space, Workspace next, {Workspace? previous}) async {
    next.validate();
    await db.insert('snapshots', {
      'space': space,
      'current': next.encode(),
      'previous': previous?.encode(),
    }, conflictAlgorithm: ConflictAlgorithm.replace);
  }
}
