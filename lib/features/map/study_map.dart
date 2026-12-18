import 'package:material_ui/material_ui.dart';

import '../../core/models/quest.dart';
import '../../core/router.dart';
import '../../core/theme/app_theme.dart';
import '../../core/widgets/quest_button.dart';
import '../campaign/campaign_controller.dart';
import '../quest/reading.dart';

class StudyMap extends StatelessWidget {
  final Campaign game;
  const StudyMap(this.game, {super.key});
  @override
  Widget build(BuildContext context) {
    final chapters = {
      for (final c in game.chapters)
        for (final q in c.quests) q.id: c,
    };
    final all = {
      for (final c in game.chapters)
        for (final q in c.quests) q.id: q,
    };
    final outline = all.values.where((q) => q.topic != null).toList();
    return ListenableBuilder(
      listenable: game,
      builder: (context, child) {
        final count = outline.where(game.done).length;
        final current = outline.where((q) => !game.done(q)).firstOrNull;
        return PageBody('Peta belajar', [
          Text(
            '${game.isWeb ? 'WEB DEV • PHP LARAVEL' : 'FONDASI DEVOPS'}   /   $count DARI ${outline.length}',
            style: tagStyle,
          ),
          tiny,
          LinearProgressIndicator(
            value: count / outline.length,
            color: mint,
            backgroundColor: line,
          ),
          gap,
          Text(
            game.isWeb
                ? 'Bangun situs Kabar Nara dari PHP dasar sampai pencarian dan pagination. Ikuti lab berurutan dalam satu proyek Laravel 13. Video WPU memakai Laravel 11.'
                : 'Buka quest untuk belajar dari kasus di Pelabuhan Nara. Coba lab di Linux, cek hasilnya, lalu jawab kuis.',
          ),
          tiny,
          if (game.isWeb)
            const Panel([WebReading()])
          else
            const SelectableText(
              '~/projects/devops-notes-api',
              style: codeStyle,
            ),
          gap,
          for (final q in outline) ...[
            _StudyStep(
              game,
              q,
              initial: q == current,
              onStart: () {
                var target = q;
                while (!game.open(target)) {
                  target = all[target.requires]!;
                }
                enter(context, game, chapters[target.id]!, target);
              },
            ),
            tiny,
          ],
          gap,
          if (!game.isWeb) const Panel([MoreReading()]),
          gap,
          const Text(
            'Seluruh materi dan kuis ada di aplikasi. Referensi tambahan bersifat opsional dan memerlukan internet.',
            style: small,
          ),
        ]);
      },
    );
  }
}

class _StudyStep extends StatelessWidget {
  final Campaign game;
  final Quest quest;
  final bool initial;
  final VoidCallback onStart;
  const _StudyStep(
    this.game,
    this.quest, {
    required this.initial,
    required this.onStart,
  });
  @override
  Widget build(BuildContext context) {
    final q = quest, done = game.done(q), open = game.open(q);
    final status = done
        ? 'Selesai'
        : open
        ? 'Tersedia'
        : 'Perlu ${game.prerequisite(q)}';
    return Panel([
      Text(
        '${q.alias}   /   ${q.kind.optional ? "OPSIONAL" : "UTAMA"}',
        style: tagStyle,
      ),
      ExpansionTile(
        shape: const Border(),
        tilePadding: EdgeInsets.zero,
        initiallyExpanded: initial,
        title: Text(q.topic!, style: heading),
        subtitle: Text(
          '$status • ${q.minutes} menit',
          style: small.copyWith(color: done ? mint : muted),
        ),
        expandedCrossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Text(q.practice!),
          tiny,
          if (!open) ...[
            Text(
              'Selesaikan prasyarat di jalur cerita untuk membuka kuis ini.',
              style: small,
            ),
            tiny,
          ],
          QuestButton(
            done
                ? 'Tinjau ${q.alias}'
                : open
                ? 'Buka ${q.alias}'
                : 'Ke prasyarat',
            onStart,
          ),
          ExpansionTile(
            tilePadding: EdgeInsets.zero,
            title: const Text('Bacaan opsional', style: small),
            children: [ReadingLinks(q)],
          ),
        ],
      ),
    ]);
  }
}
