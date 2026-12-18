import 'dart:io';

import 'package:suar/core/database/app_database.dart';
import 'package:suar/features/campaign/campaign_controller.dart';
import 'package:suar/features/progress/progress_repository.dart';
import 'package:sqflite_common_ffi/sqflite_ffi.dart';
import 'package:suar/features/campaign/campaign_repository.dart';
import 'package:suar/features/journal/portfolio_screen.dart';
import 'package:flutter_test/flutter_test.dart';

import 'helpers.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();
  test(
    'Setiap misi utama berisi materi, uji hasil dan diagnosis mandiri',
    () async {
      final campaign = await loadCampaign();
      final quests = campaign.expand((c) => c.quests);
      final mains = quests.where((q) => q.id.startsWith('M')).toList();
      expect(mains.map((q) => q.id), [
        'M1.1',
        'M1.2',
        'M1.3',
        for (var n = 2; n <= 8; n++) ...['M$n.1', 'M$n.2'],
      ]);
      for (final q in mains) {
        expect(q.guide.length, greaterThanOrEqualTo(3), reason: q.id);
        expect(q.verify, isNotEmpty, reason: q.id);
        expect(q.diagnose, isNotEmpty, reason: q.id);
        expect(q.example, contains('\n\n'), reason: q.id);
      }
      expect(quests.singleWhere((q) => q.id == 'S1').title, 'Dua jalur pesan');
    },
  );
  test('Draf dan riwayat bertahan saat SQLite dibuka ulang', () async {
    sqfliteFfiInit();
    final path =
        '${Directory.systemTemp.path}/suar-test-${DateTime.now().microsecondsSinceEpoch}.db';
    final factory = databaseFactoryFfiNoIsolate;
    addTearDown(() => factory.deleteDatabase(path));
    final chapters = await loadCampaign();
    final q = chapters.first.quests.first;
    final first = Campaign(
      chapters,
      ProgressRepository(await openGame(factory: factory, path: path)),
    );
    await first.answer(q, q.questions.first.correct);
    await first.store.write(q.id, {...first.record(q.id), 'result': '404'});
    await first.store.db.close();
    final reopened = ProgressRepository(
      await openGame(factory: factory, path: path),
    );
    addTearDown(reopened.db.close);
    await reopened.read();
    final next = Campaign(chapters, reopened);
    expect(next.passed(q), false);
    expect(next.done(q), false);
    expect(next.record(q.id)['result'], '404');
    expect((await reopened.history(q.id)).single['passed'], 1);
    final clicks = await Future.wait([
      next.answer(q, ' 1 '),
      next.answer(q, ' 1 '),
    ]);
    expect(clicks, [true, false]);
    expect(next.xp, 20);
  });
  test('33 wajib, replay, restart, side quest dan bounty', () async {
    final g = await game();
    addTearDown(g.store.db.close);
    final all = g.chapters.expand((c) => c.quests);
    expect(all.length, 43);
    expect(g.open(all.last), false);
    expect(await g.answer(all.last, all.last.questions.first.correct), false);
    for (final optional in [false, true]) {
      for (final q in all.where((q) => q.kind.optional == optional)) {
        expect(g.open(q), true);
        for (final (s, a) in q.questions.indexed) {
          expect(await g.answer(q, a.wrong), true);
          expect(g.stage(q), s);
          expect(await g.answer(q, a.correct), true);
          expect(g.stage(q), s + 1);
        }
        expect(g.done(q), true);
        expect(await g.answer(q, q.questions.last.correct), false);
        expect(g.attempts(q), q.questions.length * 2);
      }
      expect(g.lights, 8);
      expect(g.xp, optional ? 1130 : 980);
    }
    await createTables(g.store.db);
    await createTables(g.store.db);
    g.store.records.clear();
    g.store.rewards.clear();
    await g.store.read();
    expect(g.xp, 1130);
    expect(summary(g), contains('Kuis lulus'));
    expect(await g.store.db.query('attempts'), hasLength(248));
  });
  test('Transaksi hadiah gagal tidak mengubah progres', () async {
    final g = await game();
    addTearDown(g.store.db.close);
    final q = g.chapters.first.quests.first;
    await g.answer(q, q.questions.first.correct);
    await g.store.db.execute(
      "CREATE TRIGGER blocked BEFORE INSERT ON rewards BEGIN SELECT RAISE(ABORT,'test'); END",
    );
    expect(await g.answer(q, q.questions.last.correct), false);
    await g.store.read();
    expect(g.stage(q), 1);
    expect(g.record(q.id)['quizVersion'], isNull);
    expect(g.xp, 0);
    expect(g.failed, true);
  });
  test(
    'Hadiah versi lama tetap utuh dan isian tidak disalin ke jurnal',
    () async {
      final g = await game();
      addTearDown(g.store.db.close);
      final q = g.chapters.first.quests.first;
      await g.store.write(q.id, {
        'stage': 1,
        'artifact': 'catatan lama',
      }, xp: 20);
      expect(g.done(q), true);
      expect(g.passed(q), true);
      expect(summary(g), contains('catatan lama'));
      final second = g.chapters.first.quests[1];
      await g.answer(second, second.questions.first.correct);
      expect(await g.answer(second, '   '), false);
      await g.answer(second, 'teks-pribadi');
      expect(g.record(second.id).toString(), isNot(contains('teks-pribadi')));
      expect(g.xp, 20);
    },
  );
  test('Tolak bab duplikat atau prasyarat hilang', () async {
    final list = await loadCampaign();
    expect(
      () => validateCampaign([list.first, list.first]),
      throwsFormatException,
    );
    expect(
      () => validateCampaign(list.skip(1).toList()),
      throwsFormatException,
    );
  });
}
