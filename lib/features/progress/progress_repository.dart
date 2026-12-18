import 'dart:convert';

import 'package:sqflite/sqflite.dart';

import '../../core/models/quest.dart';

class ProgressRepository {
  final Database db;
  ProgressRepository(this.db);
  final records = <String, Json>{};
  final rewards = <String, int>{};
  Future<List<Map<String, Object?>>> history(String id) => db.query(
    'attempts',
    where: 'id = ?',
    whereArgs: [id],
    orderBy: 'at DESC, rowid DESC',
    limit: 20,
  );
  Future<void> read() async {
    final data = <String, Json>{
      for (final row in await db.query('records'))
        row['id'] as String: jsonDecode(row['data'] as String) as Json,
    };
    final xp = <String, int>{
      for (final row in await db.query('rewards'))
        row['id'] as String: row['xp'] as int,
    };
    records
      ..clear()
      ..addAll(data);
    rewards
      ..clear()
      ..addAll(xp);
  }

  Future<void> write(
    String id,
    Json value, {
    int? xp,
    bool? passed,
    int? stage,
  }) async {
    await db.transaction((txn) async {
      await txn.insert('records', {
        'id': id,
        'data': jsonEncode(value),
      }, conflictAlgorithm: ConflictAlgorithm.replace);
      if (passed != null) {
        await txn.insert('attempts', {
          'id': id,
          'stage': stage,
          'passed': passed ? 1 : 0,
          'at': DateTime.now().millisecondsSinceEpoch,
        });
      }
      if (xp != null) {
        await txn.insert('rewards', {
          'id': id,
          'xp': xp,
        }, conflictAlgorithm: ConflictAlgorithm.ignore);
      }
    });
    records[id] = value;
    if (xp != null) rewards.putIfAbsent(id, () => xp);
  }
}
