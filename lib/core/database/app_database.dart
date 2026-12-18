import 'package:sqflite/sqflite.dart';

Future<void> createTables(DatabaseExecutor db) async {
  await db.execute(
    'CREATE TABLE IF NOT EXISTS records (id TEXT PRIMARY KEY, data TEXT NOT NULL)',
  );
  await db.execute(
    'CREATE TABLE IF NOT EXISTS rewards (id TEXT PRIMARY KEY, xp INTEGER NOT NULL)',
  );
  await db.execute(
    'CREATE TABLE IF NOT EXISTS attempts (id TEXT, stage INTEGER, passed INTEGER, at INTEGER)',
  );
}

Future<Database> openGame({DatabaseFactory? factory, String? path}) async {
  final f = factory ?? databaseFactory;
  return f.openDatabase(
    path ?? '${await f.getDatabasesPath()}/suar.db',
    options: OpenDatabaseOptions(
      version: 1,
      onCreate: (db, _) => createTables(db),
    ),
  );
}
