import 'dart:io';

import 'package:flutter/foundation.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:integration_test/integration_test.dart';
import 'package:sqflite/sqflite.dart';
import 'package:suar/features/terminal/data/workspace_repository.dart';
import 'package:suar/features/campaign/campaign_repository.dart';
import 'package:suar/features/terminal/data/web_engine.dart';
import 'package:suar/features/terminal/domain/shell_engine.dart';
import 'package:suar/features/terminal/quest/labs.dart';

void main() {
  IntegrationTestWidgetsFlutterBinding.ensureInitialized();
  testWidgets('Worker Android offline, MQ-1, sesi dan batas', (tester) async {
    final engine = VirtualShellEngine();
    addTearDown(engine.stop);
    var w = Workspace.fresh();
    final timer = Stopwatch()..start();
    Future<String> run(String cmd, [int code = 0]) async {
      final r = await engine.run(w, cmd);
      expect(r.code, code, reason: r.err);
      if (r.next != null) {
        w = Workspace.decode(w.updated(r.next!, cmd).encode());
      }
      return r.out;
    }

    final rss = ProcessInfo.currentRss;
    expect(await run('pwd'), '$home\n');
    debugPrint(
      'Startup ${timer.elapsedMilliseconds} ms. RSS app delta ${ProcessInfo.currentRss - rss}',
    );
    timer.reset();
    final q = (await loadPaths()).values
        .expand((c) => c.first.quests)
        .firstWhere((q) => q.alias == 'MQ-1');
    for (final block in q.example.split('\n\n')) {
      await run(block);
    }
    debugPrint('MQ-1 ${timer.elapsedMilliseconds} ms');
    expect(w.cwd, project);
    expect(inspect('M1.1', w).values, everyElement(isTrue));
    final quests = (await loadCampaign()).first.quests;
    final script = quests
        .singleWhere((q) => q.id == 'M1.2')
        .example
        .split('\n\n');
    final editor = await engine.run(w, 'edit scripts/check-file.sh');
    expect(editor.edit, checker);
    final saved = await engine.run(
      w,
      '',
      operation: {'action': 'save', 'path': checker, 'body': script.first},
    );
    expect(saved.code, 0, reason: saved.err);
    w = Workspace(saved.next!);
    expect(await run(script[1]), contains('-rwxr--r--'));
    expect(await run(script[2]), '0\n1\n');
    expect(inspect('M1.2', w).values, everyElement(isTrue));
    expect((await probe(w, engine)).values, everyElement(isTrue));
    for (final id in ['D1', 'B1', 'S1']) {
      for (final block
          in quests.singleWhere((q) => q.id == id).example.split('\n\n')) {
        await run(block);
      }
      if (id == 'B1') {
        await run('echo "Gunakan status keluar" > notes/01.md');
      }
      expect(inspect(id, w).values, everyElement(isTrue));
    }
    final rename = await engine.run(
      w,
      '',
      operation: {
        'action': 'save',
        'path': 'notes/new',
        'original': '$project/notes/01.md',
        'body': 'revisi',
      },
    );
    expect(rename.code, 0, reason: rename.err);
    w = Workspace(rename.next!);
    expect(w.read('$project/notes/new'), 'revisi');
    expect(w.read('$project/notes/01.md'), isNull);
    final delete = await engine.run(
      w,
      '',
      operation: {'action': 'delete', 'path': 'notes/new'},
    );
    expect(delete.code, 0, reason: delete.err);
    w = Workspace(delete.next!);
    expect(w.read('$project/notes/new'), isNull);
    expect(await run('cat public/index.html'), '<h1>Rute Nara — v1</h1>\n');
    await run('export X=ok; false', 1);
    await engine.stop();
    expect(await run(r'echo "$X" $?'), 'ok 1\n');
    await run('nonexistent', 127);
    await run('cat /data/data/com.dimsseung.suar/databases/suar.db', 1);
    await run('curl https://example.org', 127);
    await run('cat watch.log | grep 404 > "hasil uji"');
    expect((await run('cat "hasil uji"')).trim(), '07:11 GET /index.html 404');
    await run('echo 200 > watch.log');
    expect(await run('grep -c 404 watch.log', 1), '0\n');
    final pending = engine.run(w, 'sleep 10');
    await Future<void>.delayed(const Duration(milliseconds: 100));
    timer.reset();
    await engine.stop();
    expect((await pending).code, 130);
    debugPrint('Cancel ${timer.elapsedMilliseconds} ms');
    expect((await engine.run(w, 'while true; do :; done')).code, isNot(0));
    expect(await run('pwd'), '$project\n');
  });
  testWidgets('SQLite Android, latihan mandiri dan batas ruang', (
    tester,
  ) async {
    final path =
        '${await getDatabasesPath()}/qa-terminal-${DateTime.now().microsecondsSinceEpoch}.db';
    final engine = VirtualShellEngine();
    addTearDown(engine.stop);
    addTearDown(() => deleteDatabase(path));
    var repo = await WorkspaceRepository.open(path: path);
    for (final (id, command) in [
      ('health', 'echo ok > public/health'),
      ('log', r"grep ' 404$' access.log > notes/gagal.txt"),
      ('unique', 'sort crew.txt | uniq > notes/jaga.txt'),
    ]) {
      final state = initial(id);
      final result = await engine.run(state, command);
      expect(result.code, 0, reason: result.err);
      await repo.save(id, Workspace(result.next!));
    }
    await repo.db.close();
    repo = await WorkspaceRepository.open(path: path);
    addTearDown(repo.db.close);
    for (final id in exercises.keys) {
      expect(inspect(id, await repo.read(id)).values, everyElement(isTrue));
    }
    final over = await engine.run(
      Workspace.fresh(),
      '',
      operation: {'action': 'save', 'path': 'f', 'body': 'a' * 65537},
    );
    expect(over.code, 125);
    expect(over.next, isNull);
  });
  testWidgets('Linux x86, Git dan CPython', (tester) async {
    final engine = LinuxVmEngine();
    addTearDown(engine.stop);
    final timer = Stopwatch()..start();
    final r = await engine.run(
      Workspace.fresh(),
      'uname -r; id -u; git init -b main; python3 -c "print(6*7)"',
    );
    debugPrint('VM boot + Git + Python ${timer.elapsedMilliseconds} ms');
    expect(r.code, 0, reason: r.err);
    expect(r.out, contains('1000'));
    expect(r.out, contains('42'));
    final git = await engine.run(
      Workspace.fresh(),
      'echo nara > file && git add file && git commit -m nara && git log -1 --oneline',
    );
    expect(git.code, 0, reason: git.out + git.err);
    expect(git.out, contains('nara'));
  });
}
