import 'package:flutter_test/flutter_test.dart';
import 'package:suar/app.dart';
import 'package:suar/features/campaign/campaign_controller.dart';
import 'package:suar/features/campaign/learning_path.dart';
import 'package:suar/features/journal/portfolio_screen.dart';
import 'package:suar/features/progress/progress_repository.dart';

import 'helpers.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  test('Profil lama, progres, jurnal dan riwayat tetap terpisah', () async {
    final g = await game();
    addTearDown(g.store.db.close);
    await g.note('profile', {'reduced': true});
    expect(g.path, LearningPath.devops);
    final linux = g.chapters.first.quests.first;
    for (final question in linux.questions) {
      await g.answer(linux, question.correct);
    }
    await g.note('journal1', {'Capaian': 'Log lama'});
    await g.note('profile', {'path': LearningPath.web.name});
    final php = g.chapters.first.quests.first;
    expect(g.reduced, true);
    expect(await g.answer(linux, linux.questions.first.correct), false);
    expect(g.done(php), false);
    expect(g.xp, 0);
    expect(await g.history(php), isEmpty);
    expect(summary(g), isNot(contains('Log lama')));
    await g.note('journal1', {'Capaian': 'Array PHP'});
    await g.answer(php, php.questions.first.correct);

    final store = ProgressRepository(g.store.db);
    await store.read();
    final resumed = Campaign(g.paths, store);
    expect(resumed.path, LearningPath.web);
    expect(resumed.stage(php), 1);
    expect(await resumed.history(php), hasLength(1));
    expect(summary(resumed), contains('Array PHP'));
    await resumed.note('profile', {'path': LearningPath.devops.name});
    expect(resumed.xp, 20);
    expect(resumed.done(linux), true);
    expect(await resumed.history(linux), hasLength(2));
    expect(summary(resumed), contains('Log lama'));
    expect(summary(resumed), isNot(contains('Array PHP')));
  });

  test(
    '17 quest Web Dev membuka empat suar tanpa memengaruhi DevOps',
    () async {
      final g = await game();
      addTearDown(g.store.db.close);
      await g.note('profile', {'path': LearningPath.web.name});
      final quests = g.chapters.expand((c) => c.quests);
      expect(quests.map((q) => q.alias), [
        for (var i = 1; i <= 17; i++) 'WEB-$i',
      ]);
      expect(quests.expand((q) => q.questions), hasLength(50));
      expect(g.open(quests.last), false);
      for (final c in g.chapters) {
        for (final q in c.quests) {
          expect(g.next(c), q);
          expect(q.topic, isNotEmpty);
          expect(q.guide.length, greaterThanOrEqualTo(3));
          expect(q.example, contains('\n\n'));
          expect(q.verify, isNotEmpty);
          expect(q.diagnose, isNotEmpty);
          expect(
            q.reading.first.$2,
            startsWith('https://www.youtube.com/watch?v='),
          );
          for (final item in q.questions) {
            expect(await g.answer(q, item.correct), true);
          }
          expect(g.done(q), true);
        }
      }
      expect(g.lights, 4);
      expect(g.current, 3);
      expect(g.xp, 500);
      await g.note('profile', {'path': LearningPath.devops.name});
      expect(g.xp, 0);
      expect(g.lights, 0);
    },
  );

  testWidgets('Pilih Web Dev, buka materi dan pindah dari bab tinggi DevOps', (
    tester,
  ) async {
    final g = await tester.runAsync(game);
    addTearDown(g!.store.db.close);
    await tester.pumpWidget(MyApp(load: () async => g));
    await tester.pumpAndSettle();
    Future<void> press(String text) async {
      final target = find.text(text).first;
      await tester.ensureVisible(target);
      await tester.pumpAndSettle();
      await tester.tap(target);
      await tester.runAsync(() => waitSave(g));
      await tester.pumpAndSettle();
    }

    await press('Web Dev');
    expect(find.text('PHP'), findsOneWidget);
    await press('Mulai petualangan');
    expect(find.text('0 / 4 SUAR'), findsOneWidget);
    await tester.tap(find.byTooltip('Peta belajar'));
    await tester.pumpAndSettle();
    expect(find.textContaining('0 DARI 17'), findsOneWidget);
    expect(find.textContaining('Playlist WPU'), findsOneWidget);
    await press('Buka WEB-1');
    expect(find.text('LAB WEB'), findsOneWidget);
    await press('Kuis');
    await press(g.chapters.first.quests.first.questions.first.correct);
    expect(g.stage(g.chapters.first.quests.first), 1);
    await tester.pageBack();
    await tester.pumpAndSettle();
    await tester.pageBack();
    await tester.pumpAndSettle();
    await press('DevOps');
    expect(find.text('0 / 8 SUAR'), findsOneWidget);
    await press('8   Suar Utama');
    await press('Web Dev');
    expect(find.text('Lanjutkan • Kabar pertama'), findsOneWidget);
    await tester.tap(find.byTooltip('Profil'));
    await tester.pumpAndSettle();
    await press('DevOps');
    await press('Simpan profil');
    expect(find.text('Mulai • Buku piket'), findsOneWidget);
  });
}
