import 'package:material_ui/material_ui.dart';

import '../../core/models/quest.dart';
import '../../core/theme/app_theme.dart';
import '../../core/widgets/quest_button.dart';
import '../../core/widgets/sea.dart';
import '../campaign/campaign_controller.dart';
import 'lab_card.dart';

class QuestScreen extends StatefulWidget {
  final Campaign g;
  final Chapter chapter;
  final Quest q;
  const QuestScreen(this.g, this.chapter, this.q, {super.key});
  @override
  State<QuestScreen> createState() => _QuestState();
}

class _QuestState extends State<QuestScreen> {
  Quest get q => widget.q;
  Campaign get g => widget.g;
  int? replay;
  int hints = 0;
  String message = '';
  bool correct = false;
  bool quiz = false;
  final answer = TextEditingController();
  final scroll = ScrollController();
  @override
  void dispose() {
    answer.dispose();
    scroll.dispose();
    super.dispose();
  }

  void switchView(bool value) {
    FocusScope.of(context).unfocus();
    scroll.jumpTo(0);
    setState(() => quiz = value);
  }

  Future<void> choose(Question question, String option) async {
    if (g.busy || option.trim().isEmpty) return;
    final right = question.matches(option);
    final practice = replay != null;
    if (!practice && !await g.answer(q, option)) return;
    if (!mounted) return;
    FocusScope.of(context).unfocus();
    answer.clear();
    setState(() {
      if (practice && right) {
        replay = replay! + 1;
        if (replay == q.questions.length) replay = null;
      }
      correct = right;
      hints = right ? 0 : 1;
      message = right
          ? 'Tepat. ${question.why}'
          : 'Belum tepat. ${question.why}';
    });
    scroll.jumpTo(0);
  }

  @override
  Widget build(BuildContext context) => ListenableBuilder(
    listenable: g,
    builder: (context, _) {
      final step = replay ?? g.stage(q);
      final complete = step == q.questions.length;
      return Scaffold(
        appBar: AppBar(
          title: Text(q.alias),
          actions: [
            TextButton.icon(
              onPressed: g.busy ? null : () => switchView(!quiz),
              icon: Icon(quiz ? Icons.menu_book_outlined : Icons.quiz_outlined),
              label: Text(
                quiz
                    ? 'Materi'
                    : complete
                    ? 'Hasil'
                    : 'Kuis',
              ),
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
                Text(
                  '${q.kind.label.toUpperCase()}   /   ${q.minutes} MNT   /   ${q.kind.xp} XP',
                  style: tagStyle,
                ),
                tiny,
                Text(q.title, style: titleStyle),
                gap,
                if (q.kind == Kind.boss) ...[
                  Sea(
                    g.chapters.indexOf(widget.chapter) + 1,
                    lit: complete,
                    reduced: g.reduced,
                    boss: true,
                    hits: step.clamp(0, 3),
                  ),
                  gap,
                ],
                if (!quiz) ...[
                  LabCard(widget.chapter, q, web: g.isWeb),
                  gap,
                  QuestButton(
                    complete
                        ? 'Lihat hasil'
                        : step == 0
                        ? 'Mulai kuis'
                        : 'Lanjutkan kuis',
                    () => switchView(true),
                  ),
                ] else ...[
                  if (g.failed) ...[
                    const Text(
                      'Gagal menyimpan. Cek ruang penyimpanan dan coba lagi.',
                      style: TextStyle(color: coral),
                    ),
                    gap,
                  ],
                  if (message.isNotEmpty) ...[
                    Semantics(
                      liveRegion: true,
                      child: Text(
                        message,
                        style: TextStyle(color: correct ? mint : coral),
                      ),
                    ),
                    gap,
                  ],
                  if (complete) ...[
                    Panel([
                      Text(
                        g.record(q.id)['quizVersion'] == 2
                            ? 'Kuis lulus'
                            : 'Quest sudah selesai',
                        style: titleStyle,
                      ),
                      tiny,
                      Text(
                        '${q.kind.xp} XP tercatat • ${g.attempts(q)} percobaan',
                        style: tagStyle,
                      ),
                      gap,
                      if (q.kind == Kind.boss) ...[
                        Text(widget.chapter.ending),
                        gap,
                      ],
                      const Text(
                        'Progres tersimpan. Aplikasi menilai jawaban dan tidak memeriksa terminal laptop.',
                        style: small,
                      ),
                      gap,
                      QuestButton(
                        'Kembali ke peta',
                        () => Navigator.pop(context),
                      ),
                      TextButton(
                        onPressed: () => setState(() {
                          replay = 0;
                          message = '';
                          hints = 0;
                        }),
                        child: const Text('Ulangi kuis tanpa XP'),
                      ),
                    ]),
                  ] else
                    _question(step),
                ],
              ],
            ),
          ),
        ),
      );
    },
  );

  Widget _question(int step) {
    final item = q.questions[step];
    return Panel([
      Text(
        '${replay == null ? "KUIS LAB" : "LATIHAN ULANG"}   ${step + 1} / ${q.questions.length}',
        style: tagStyle,
      ),
      tiny,
      LinearProgressIndicator(value: step / q.questions.length, color: mint),
      gap,
      Text(q.stages[step], style: small),
      tiny,
      Text(item.prompt, style: heading),
      gap,
      if (item.input) ...[
        TextField(
          key: const ValueKey('labAnswer'),
          controller: answer,
          enabled: !g.busy,
          maxLength: 96,
          autocorrect: false,
          enableSuggestions: false,
          style: codeStyle,
          decoration: const InputDecoration(labelText: 'Jawaban singkat'),
          onSubmitted: (s) => choose(item, s),
        ),
        ListenableBuilder(
          listenable: answer,
          builder: (_, child) => QuestButton(
            'Periksa jawaban',
            g.busy || answer.text.trim().isEmpty
                ? null
                : () => choose(item, answer.text),
          ),
        ),
      ] else
        for (final value in item.options) ...[
          OutlinedButton(
            style: OutlinedButton.styleFrom(minimumSize: const Size(48, 52)),
            onPressed: g.busy ? null : () => choose(item, value),
            child: Text(value, textAlign: TextAlign.center),
          ),
          tiny,
        ],
      gap,
      if (hints > 0)
        Text(
          hints == 1
              ? 'Nila • Cocokkan jawabanmu dengan keluaran lab.'
              : hints == 2
              ? q.lesson
              : item.why,
          style: small,
        ),
      if (hints < 3)
        TextButton(
          onPressed: () => setState(() => hints++),
          child: Text('Petunjuk ${hints + 1} / 3'),
        ),
      const Text(
        'Jawab semua soal dengan benar untuk lulus. Gunakan Materi untuk melihat lab lagi. Jangan masukkan rahasia.',
        style: small,
      ),
    ], border: q.kind == Kind.boss ? coral : line);
  }
}
