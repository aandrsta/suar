import 'package:suar/app.dart';
import 'package:suar/core/database/app_database.dart';
import 'package:suar/features/campaign/campaign_controller.dart';
import 'package:suar/features/campaign/campaign_repository.dart';
import 'package:suar/features/progress/progress_repository.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:integration_test/integration_test.dart';
import 'package:sqflite/sqflite.dart';

void main() {
  IntegrationTestWidgetsFlutterBinding.ensureInitialized();
  testWidgets('SQLite Android, progres dan epilog', (tester) async {
    final path =
        '${await getDatabasesPath()}/qa-${DateTime.now().microsecondsSinceEpoch}.db';
    final db = await openGame(path: path);
    final game = Campaign(await loadCampaign(), ProgressRepository(db));
    addTearDown(() async {
      await db.close();
      await deleteDatabase(path);
    });
    await game.note('profile', {'Linux': 'Pengguna harian'});
    await tester.pumpWidget(MyApp(load: () async => game));
    await tester.pumpAndSettle();
    expect(find.text('Pos Jaga'), findsOneWidget);
    for (final chapter in game.chapters) {
      while (game.next(chapter) != null) {
        final q = game.next(chapter)!;
        for (final item in q.questions) {
          expect(await game.answer(q, item.correct), isTrue);
        }
        expect(game.done(q), isTrue);
      }
    }
    await db.close();
    final reopened = await openGame(path: path);
    addTearDown(reopened.close);
    final store = ProgressRepository(reopened);
    await store.read();
    final session = Campaign(game.chapters, store);
    expect(session.xp, 980);
    await tester.pumpWidget(
      MyApp(key: const ValueKey('restart'), load: () async => session),
    );
    await tester.pumpAndSettle();
    expect(find.text('Ujian guild junior'), findsOneWidget);
  });
}
