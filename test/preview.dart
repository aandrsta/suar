import 'dart:io';
import 'dart:ui' as ui;

import 'package:suar/app.dart';
import 'package:flutter/services.dart';
import 'package:flutter/rendering.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

import 'helpers.dart';

import 'package:suar/core/theme/app_theme.dart';
import 'package:suar/features/quest/quest_screen.dart';

void main() {
  testWidgets('Peta portrait untuk inspeksi visual', (tester) async {
    tester.view.devicePixelRatio = 1;
    tester.view.physicalSize = const Size(390, 844);
    addTearDown(tester.view.reset);
    final g = await tester.runAsync(() async {
      final body = FontLoader(bodyFont);
      for (final weight in ['Regular', 'Medium', 'Bold']) {
        body.addFont(rootBundle.load('assets/fonts/$bodyFont-$weight.ttf'));
      }
      await body.load();
      for (final font in ['PixelifySans', 'JetBrainsMono']) {
        final loader = FontLoader(font)
          ..addFont(rootBundle.load('assets/fonts/$font.ttf'));
        await loader.load();
      }
      final icons = FontLoader('MaterialIcons')
        ..addFont(rootBundle.load('fonts/MaterialIcons-Regular.otf'));
      await icons.load();
      final data = await game();
      await data.note('profile', {
        'Linux': 'Pengguna harian',
        'Waktu per pekan': '4 jam',
      });
      return data;
    });
    addTearDown(g!.store.db.close);
    final key = GlobalKey();
    await tester.pumpWidget(
      RepaintBoundary(
        key: key,
        child: MyApp(load: () async => g),
      ),
    );
    await tester.pumpAndSettle();
    expect(find.text('Pos Jaga'), findsOneWidget);
    Future<void> capture(String name) async {
      await tester.runAsync(() async {
        final boundary =
            key.currentContext!.findRenderObject()! as RenderRepaintBoundary;
        final img = await boundary.toImage(pixelRatio: 2);
        final bytes = await img.toByteData(format: ui.ImageByteFormat.png);
        await File('build/$name-preview.png')
            .writeAsBytes(bytes!.buffer.asUint8List());
        img.dispose();
      });
    }

    await capture('map');
    await tester.tap(find.byTooltip('Peta belajar'));
    await tester.pumpAndSettle();
    await capture('study');
    await tester.pageBack();
    await tester.pumpAndSettle();
    await tester.tap(find.text('Web Dev'));
    await tester.runAsync(() => waitSave(g));
    await tester.pumpAndSettle();
    await capture('web');
    await tester.tap(find.byTooltip('Peta belajar'));
    await tester.pumpAndSettle();
    await capture('web-study');
    await tester.pageBack();
    await tester.pumpAndSettle();
    await tester.tap(find.text('DevOps'));
    await tester.runAsync(() => waitSave(g));
    await tester.pumpAndSettle();
    await tester.pumpWidget(
      RepaintBoundary(
        key: key,
        child: MaterialApp(
          debugShowCheckedModeBanner: false,
          theme: gameTheme(),
          home: QuestScreen(g, g.chapters.first, g.chapters.first.quests[2]),
        ),
      ),
    );
    await tester.pumpAndSettle();
    await capture('mq3');
  });
}
