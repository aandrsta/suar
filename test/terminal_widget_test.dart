import 'package:material_ui/material_ui.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:sqflite_common_ffi/sqflite_ffi.dart';
import 'package:suar/core/theme/app_theme.dart';
import 'package:suar/features/terminal/application/terminal_controller.dart';
import 'package:suar/features/terminal/data/workspace_repository.dart';
import 'package:suar/features/terminal/domain/shell_engine.dart';
import 'package:suar/features/terminal/presentation/terminal_screen.dart';
import 'package:suar/features/campaign/campaign_repository.dart';

class RecordingEngine implements ShellEngine {
  final calls = <String>[];
  @override
  Future<ShellResult> run(
    Workspace workspace,
    String command, {
    Json? operation,
  }) async {
    calls.add(command);
    return ShellResult(command, '', 0, next: workspace.state);
  }

  @override
  Future<void> stop() async {}
}

void main() {
  testWidgets(
    '320 dp, keyboard terbuka, input, panel, konfirmasi dan riwayat',
    (tester) async {
      tester.view.devicePixelRatio = 1;
      tester.view.physicalSize = const Size(320, 568);
      tester.view.viewInsets = const FakeViewPadding(bottom: 260);
      addTearDown(tester.view.reset);
      final q = (await loadCampaign()).first.quests.first;
      sqfliteFfiInit();
      final db = await tester.runAsync(
        () => WorkspaceRepository.open(
          factory: databaseFactoryFfiNoIsolate,
          path: inMemoryDatabasePath,
        ),
      );
      addTearDown(db!.db.close);
      final runtime = RecordingEngine();
      final session = TerminalController(
        q.id,
        repository: db,
        runtime: runtime,
      );
      await tester.pumpWidget(
        MaterialApp(
          theme: gameTheme(),
          home: TerminalScreen(quest: q, controller: session),
        ),
      );
      await tester.pumpAndSettle();
      expect(tester.takeException(), isNull);
      final input = find.byKey(const ValueKey('command'));
      String text() => tester.widget<TextField>(input).controller!.text;
      await tester.enterText(input, 'pw');
      await tester.tap(find.text('TAB'));
      expect(text(), 'pwd ');
      await tester.enterText(input, 'cat no');
      await tester.tap(find.text('TAB'));
      expect(text(), 'cat notes/');
      await tester.tap(find.text('CTRL'));
      await tester.pump();
      await tester.tap(find.text('C'));
      expect(text(), '');
      await tester.tap(find.byTooltip('Objektif dan materi'));
      await tester.pumpAndSettle();
      final example = find.text('Masukkan bagian 1');
      await tester.ensureVisible(example);
      await tester.pumpAndSettle();
      await tester.tap(example);
      await tester.pumpAndSettle();
      expect(text(), q.example.split('\n\n').first);
      expect(runtime.calls, isEmpty);
      await tester.tap(find.byTooltip('Jalankan'));
      await tester.pumpAndSettle();
      expect(find.text('Jalankan semua baris?'), findsOneWidget);
      await tester.tap(find.text('Batal'));
      await tester.pumpAndSettle();
      expect(runtime.calls, isEmpty);
      await tester.enterText(input, 'pwd');
      await tester.tap(find.byTooltip('Jalankan'));
      await tester.pumpAndSettle();
      expect(runtime.calls, ['pwd']);
      await tester.tap(find.text('↑'));
      expect(text(), 'pwd');
      await tester.tap(find.text('↓'));
      expect(text(), '');
      expect(tester.takeException(), isNull);
    },
  );
}
