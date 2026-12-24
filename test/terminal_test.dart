import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:sqflite_common_ffi/sqflite_ffi.dart';
import 'package:suar/features/terminal/domain/shell_engine.dart';
import 'package:suar/features/terminal/data/workspace_repository.dart';
import 'package:suar/features/terminal/quest/labs.dart';

import 'helpers.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();
  test('Riwayat, batas file dan isolasi latihan', () {
    var w = Workspace.fresh();
    for (int i = 0; i < 150; i++) {
      w = w.updated(w.state, 'echo $i');
    }
    expect(w.history.length, 80);
    expect(w.read('$home/access.log'), isNull);
    for (final id in exercises.keys) {
      expect(inspect(id, initial(id)).values.single, isFalse);
    }
    w.files['$home/f'] = ['é' * 32769, 420];
    expect(w.validate, throwsFormatException);
  });
  test('Snapshot, pemulihan dan reset tidak mengubah XP atau jurnal', () async {
    final g = await game();
    addTearDown(g.store.db.close);
    final q = g.chapters.first.quests.first;
    for (final item in q.questions) {
      await g.answer(q, item.correct);
    }
    await g.note('journal1', {'catatan': 'Nara'});
    final dir = await Directory.systemTemp.createTemp('suar-qa');
    addTearDown(() => dir.delete(recursive: true));
    Future<WorkspaceRepository> open() => WorkspaceRepository.open(
      factory: databaseFactoryFfiNoIsolate,
      path: '${dir.path}/qa.db',
    );
    var db = await open();
    final w = Workspace.fresh();
    w.files['$home/f'] = ['tetap', 420];
    await db.save('campaign', w);
    await db.save('playground', initial('log'));
    await db.db.close();
    db = await open();
    addTearDown(db.db.close);
    expect((await db.read('campaign')).read('$home/f'), 'tetap');
    await db.save('campaign', Workspace.fresh(), previous: w);
    await db.db.update(
      'snapshots',
      {'current': '{'},
      where: 'space=?',
      whereArgs: ['campaign'],
    );
    expect((await db.read('campaign')).read('$home/f'), 'tetap');
    await db.save('campaign', Workspace.fresh());
    expect((await db.read('campaign')).read('$home/f'), isNull);
    expect((await db.read('playground')).read('$home/access.log'), isNotNull);
    await g.store.read();
    expect(g.xp, 20);
    expect(g.record('journal1')['catatan'], 'Nara');
  });
  test('Validasi MQ-1 menggunakan isi dan status, tanpa riwayat', () {
    final w = Workspace.fresh();
    for (final p in [
      project,
      '$project/scripts',
      '$project/public',
      '$project/notes',
    ]) {
      w.files[p] = [null, 493];
    }
    w.files['$project/watch.log'] = [
      '07:10 GET /health 200\n07:11 GET /index.html 404\n',
      420,
    ];
    w.files['$project/public/health'] = ['ok', 420];
    w.files['$project/public/index.html'] = ['<h1>Rute Nara — v1</h1>', 420];
    expect(inspect('M1.1', w).values, everyElement(isTrue));
    w.files['$project/watch.log'] = ['07:10 GET /404 200\n', 420];
    expect(inspect('M1.1', w).values.where((v) => !v).length, 2);
  });
}
