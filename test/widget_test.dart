import 'package:suar/app.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

import 'helpers.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();
  testWidgets('Peta belajar mengikuti outline dan gerbang kampanye', (
    tester,
  ) async {
    final g = await tester.runAsync(game);
    addTearDown(g!.store.db.close);
    await tester.runAsync(
      () => g.note('profile', {'Linux': 'Pengguna harian'}),
    );
    final outline = g.chapters
        .expand((c) => c.quests)
        .where((q) => q.topic != null)
        .toList();
    expect(outline.map((q) => q.alias), [
      'MQ-1',
      'MQ-2',
      'MQ-3',
      'MQ-4',
      'SQ-1',
      'BOUNTY-1',
    ]);
    expect(
      outline
          .take(3)
          .expand((q) => q.reading)
          .where((r) => r.$2.contains('labex.io'))
          .map((r) => Uri.parse(r.$2).pathSegments.last),
      ['command-line', 'text-fu', 'permissions', 'processes', 'network-basics'],
    );
    await tester.pumpWidget(MyApp(load: () async => g));
    await tester.pumpAndSettle();
    await tester.tap(find.byTooltip('Peta belajar'));
    await tester.pumpAndSettle();
    expect(find.textContaining('0 DARI 6'), findsOneWidget);
    Future<void> press(String label) async {
      final f = find.text(label);
      await tester.ensureVisible(f);
      await tester.pumpAndSettle();
      await tester.tap(f);
      await tester.pumpAndSettle();
    }

    await press('Bedah workflow GitHub Actions');
    expect(find.textContaining('Quickstart for GitHub Actions'), findsNothing);
    final optional = find.text('Bacaan opsional').last;
    await tester.ensureVisible(optional);
    await tester.pumpAndSettle();
    await tester.tap(optional);
    await tester.pumpAndSettle();
    expect(
      find.textContaining('Quickstart for GitHub Actions'),
      findsOneWidget,
    );
    await press('Ke prasyarat');
    expect(find.text('Buku piket'), findsOneWidget);
    expect(find.text('PELAJARAN'), findsOneWidget);
    expect(find.text('CEK HASIL'), findsOneWidget);
    expect(find.byIcon(Icons.open_in_new), findsNothing);
    await press('Hasilmu berbeda?');
    expect(find.text(outline.first.diagnose!), findsOneWidget);
    await tester.pageBack();
    await tester.pumpAndSettle();
    expect(g.open(outline.last), false);
    await tester.runAsync(() async {
      for (final q in [
        ...g.chapters.first.quests.where((q) => !q.kind.optional),
        outline[3],
      ]) {
        for (final item in q.questions) {
          expect(await g.answer(q, item.correct), true);
        }
      }
    });
    await tester.pumpAndSettle();
    expect(find.textContaining('4 DARI 6'), findsOneWidget);
    expect(g.open(outline[4]), true);
    expect(g.open(outline.last), true);
    await press('Buka BOUNTY-1');
    expect(find.text('Bedah workflow Actions'), findsOneWidget);
  });
  testWidgets('Profil, peta, kuis, MQ-3 dan boss', (tester) async {
    final g = await tester.runAsync(game);
    addTearDown(g!.store.db.close);
    await tester.pumpWidget(MyApp(load: () async => g));
    await tester.pumpAndSettle();
    expect(find.text('Penjaga Delapan Suar'), findsOneWidget);
    Future<void> press(String text) async {
      final target = find.text(text).first;
      await tester.ensureVisible(target);
      await tester.pumpAndSettle();
      await tester.tap(target);
      await tester.pumpAndSettle();
    }

    await press('Mulai petualangan');
    await tester.runAsync(() => waitSave(g));
    await tester.pumpAndSettle();
    expect(find.text('Pos Jaga'), findsOneWidget);
    await press('Golem Hijau');
    expect(find.textContaining('Selesaikan D1'), findsOneWidget);
    await press('Mulai • Buku piket');
    await press('Kuis');
    await press('/index.html');
    await tester.runAsync(() => waitSave(g));
    await tester.pumpAndSettle();
    expect(find.text('BUKTI MANDIRI'), findsNothing);
    final field = find.byKey(const ValueKey('labAnswer'));
    await tester.enterText(field, '2');
    await press('Periksa jawaban');
    await tester.runAsync(() => waitSave(g));
    await tester.pumpAndSettle();
    expect(g.xp, 0);
    await tester.enterText(field, '1');
    await press('Periksa jawaban');
    await tester.runAsync(() => waitSave(g));
    await tester.pumpAndSettle();
    await press('Kembali ke peta');
    expect(g.xp, 20);
    expect(find.text('Mulai • Suara shell'), findsOneWidget);
    for (final q in g.chapters.first.quests.skip(1).take(4)) {
      await press('Mulai • ${q.title}');
      await press('Kuis');
      for (final (s, item) in q.questions.indexed) {
        if (q.id == 'B1' && s == 1) {
          await press(item.wrong);
          await tester.runAsync(() => waitSave(g));
          await tester.pumpAndSettle();
          expect(g.stage(q), 1);
          await tester.pageBack();
          await tester.pumpAndSettle();
          await press('Lanjutkan • ${q.title}');
          await press('Kuis');
          expect(find.text(item.prompt), findsOneWidget);
        }
        if (item.input) {
          await tester.enterText(field, item.correct);
          await press('Periksa jawaban');
        } else {
          await press(item.correct);
        }
        await tester.runAsync(() => waitSave(g));
        await tester.pumpAndSettle();
      }
      expect(find.text('Kuis lulus'), findsOneWidget);
      await tester.runAsync(() => waitSave(g));
      await tester.pumpAndSettle();
      await press('Kembali ke peta');
    }
    expect(g.xp, 140);
    await press('Berlayar ke bab berikutnya');
    expect(find.text('Arsip Pasang'), findsOneWidget);
  });
  for (final width in [320, 412]) {
    testWidgets('Profil dan peta $width dengan teks besar', (tester) async {
      tester.view.devicePixelRatio = 1;
      tester.view.physicalSize = Size(
        width.toDouble(),
        width == 320 ? 640 : 915,
      );
      addTearDown(tester.view.reset);
      final g = await tester.runAsync(game);
      addTearDown(g!.store.db.close);
      await tester.pumpWidget(MyApp(load: () async => g));
      await tester.pumpAndSettle();
      tester.platformDispatcher.textScaleFactorTestValue = 2;
      addTearDown(tester.platformDispatcher.clearTextScaleFactorTestValue);
      await tester.pumpAndSettle();
      expect(tester.takeException(), isNull);
      await tester.runAsync(() => g.note('profile', {'reduced': true}));
      await tester.pumpAndSettle();
      expect(tester.takeException(), isNull);
    });
  }
}
