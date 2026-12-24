import 'package:material_ui/material_ui.dart';

import '../../core/models/quest.dart';
import '../../core/router.dart';
import '../../core/theme/app_theme.dart';
import '../../core/widgets/quest_button.dart';
import '../../core/widgets/sea.dart';
import '../../core/widgets/logo.dart';
import '../campaign/campaign_controller.dart';
import '../journal/journal_screen.dart';
import '../journal/portfolio_screen.dart';
import '../terminal/presentation/terminal_screen.dart';
import 'path_picker.dart';
import 'profile.dart';
import 'study_map.dart';

class MapScreen extends StatefulWidget {
  final Campaign g;
  const MapScreen(this.g, {super.key});
  @override
  State<MapScreen> createState() => _MapState();
}

class _MapState extends State<MapScreen> {
  late int index = widget.g.current;
  final scroll = ScrollController();
  @override
  void dispose() {
    scroll.dispose();
    super.dispose();
  }

  void select(int i) {
    setState(() => index = i);
    scroll.jumpTo(0);
  }

  @override
  Widget build(BuildContext context) {
    final g = widget.g, c = g.chapters[index], q = g.next(c);
    final lit = g.done(c.boss), locked = index > g.current;
    return Scaffold(
      appBar: AppBar(
        title: const GameLogo(),
        actions: [
          IconButton(
            tooltip: 'Suar To Go',
            onPressed: () => visit(context, const TerminalScreen()),
            icon: const Icon(Icons.terminal, color: mint),
          ),
          IconButton(
            tooltip: 'Peta belajar',
            onPressed: () => visit(context, StudyMap(g)),
            icon: const Icon(Icons.school_outlined),
          ),
          IconButton(
            tooltip: 'Jurnal',
            onPressed: () => visit(context, JournalScreen(g, index)),
            icon: const Icon(Icons.menu_book_rounded),
          ),
          IconButton(
            tooltip: 'Profil',
            onPressed: () => visit(context, Profile(g)),
            icon: const Icon(Icons.person_outline),
          ),
        ],
      ),
      body: SafeArea(
        child: SingleChildScrollView(
          controller: scroll,
          padding: pad,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              PathPicker(
                g.path,
                onChanged: g.busy
                    ? null
                    : (path) async {
                        final ok = await g.note('profile', {'path': path.name});
                        if (context.mounted && !ok) {
                          feedbackText(
                            context,
                            'Gagal mengganti jalur. Coba lagi.',
                          );
                        }
                      },
              ),
              gap,
              Wrap(
                alignment: WrapAlignment.spaceBetween,
                spacing: 12,
                runSpacing: 6,
                children: [
                  Text('LV ${g.level}   /   ${g.xp} XP', style: tagStyle),
                  Text(
                    '${g.lights} / ${g.chapters.length} SUAR',
                    style: tagStyle.copyWith(color: mint),
                  ),
                ],
              ),
              tiny,
              LinearProgressIndicator(
                value: g.lights / g.chapters.length,
                backgroundColor: line,
                color: mint,
                minHeight: 4,
              ),
              gap,
              Sea(index + 1, lit: lit, reduced: g.reduced),
              gap,
              Text(
                'BAB 0${index + 1}   /   ${c.topic.toUpperCase()}',
                style: tagStyle,
              ),
              tiny,
              Text(c.place, style: titleStyle),
              tiny,
              Text(
                locked
                    ? 'Nyalakan suar di ${g.chapters[index - 1].place} untuk masuk.'
                    : lit
                    ? c.ending
                    : 'Nila   “${c.story}”',
              ),
              gap,
              if (q != null)
                QuestButton(
                  '${g.attempts(q) > 0 ? "Lanjutkan" : "Mulai"} • ${q.title}',
                  () => enter(context, g, c, q),
                )
              else if (lit && index == g.chapters.length - 1)
                QuestButton(
                  'Ujian guild junior',
                  () => visit(context, PortfolioScreen(g)),
                )
              else
                QuestButton(
                  lit ? 'Berlayar ke bab berikutnya' : 'Kembali ke pulau aktif',
                  () => select(lit ? index + 1 : g.current),
                ),
              gap,
              if (lit)
                Text('Lencana   •   Penjaga ${c.place}', style: tagStyle),
              for (final a in c.quests) ...[
                tiny,
                _Node(g, c, a, active: a == q),
              ],
              gap,
              const Text('PETA PELAYARAN', style: tagStyle),
              tiny,
              for (final (i, isle) in g.chapters.indexed)
                ListTile(
                  selected: i == index,
                  selectedTileColor: panel,
                  leading: Icon(
                    i > g.current
                        ? Icons.lock_outline
                        : g.done(isle.boss)
                        ? Icons.wb_sunny
                        : Icons.sailing_outlined,
                  ),
                  title: Text('${i + 1}   ${isle.place}'),
                  subtitle: Text(isle.topic),
                  onTap: () => select(i),
                ),
              gap,
              Text(
                'Tempo • ${g.record("profile")["Waktu per pekan"]} per pekan. Saat kuliah padat, ambil jeda tanpa kehilangan XP.',
                style: small,
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _Node extends StatelessWidget {
  final Campaign g;
  final Chapter chapter;
  final Quest quest;
  final bool active;
  const _Node(this.g, this.chapter, this.quest, {required this.active});
  @override
  Widget build(BuildContext context) {
    final q = quest;
    final icon = switch (q.kind) {
      Kind.main => Icons.flag_outlined,
      Kind.dungeon => Icons.castle_outlined,
      Kind.boss => Icons.shield_outlined,
      Kind.side => Icons.auto_awesome,
      Kind.bounty => Icons.local_fire_department_outlined,
    };
    final color = g.done(q)
        ? mint
        : active
        ? gold
        : muted;
    return Material(
      color: panel,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(10),
        side: BorderSide(color: active ? gold : line),
      ),
      child: ListTile(
        leading: Icon(
          !g.open(q)
              ? Icons.lock_outline
              : g.done(q)
              ? Icons.workspace_premium
              : icon,
          color: color,
        ),
        title: Text(q.title),
        subtitle: Text(
          '${q.alias} • ${q.kind.label} • ${q.minutes} mnt\n${g.done(q)
              ? "Selesai"
              : g.open(q)
              ? "${q.kind.xp} XP"
              : "Perlu ${g.prerequisite(q)}"}',
          style: small,
        ),
        onTap: () => enter(context, g, chapter, q),
      ),
    );
  }
}
