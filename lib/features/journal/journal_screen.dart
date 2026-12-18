import 'package:material_ui/material_ui.dart';

import '../../core/router.dart';
import '../../core/widgets/quest_button.dart';
import '../../core/theme/app_theme.dart';
import '../campaign/campaign_controller.dart';
import 'portfolio_screen.dart';

class JournalScreen extends StatelessWidget {
  final Campaign g;
  final int index;
  const JournalScreen(this.g, this.index, {super.key});
  @override
  Widget build(BuildContext context) {
    final c = g.chapters[index];
    return PageBody('Jurnal • Bab ${index + 1}', [
      Text(c.place, style: titleStyle),
      tiny,
      const Text('Progres kuis dan catatan opsional', style: small),
      gap,
      for (final q in c.quests) ...[
        Panel([
          Text(q.title, style: tagStyle),
          tiny,
          Text(
            '${g.attempts(q)} percobaan • ${g.done(q) ? (g.record(q.id)["quizVersion"] == 2 ? "Kuis lulus" : "Selesai sebelumnya") : "${g.stage(q)}/${q.questions.length} tahap"}',
          ),
          if (g.record(q.id)['last'] != null)
            Text('Jawaban terakhir • ${g.record(q.id)["last"]}', style: small),
          for (final k in ['ciMode', 'artifact', 'result', 'reason'])
            if (g.record(q.id)[k] != null)
              Text(g.record(q.id)[k], style: small),
          if (g.attempts(q) > 0)
            ExpansionTile(
              tilePadding: EdgeInsets.zero,
              title: const Text('Riwayat terbaru'),
              children: [
                FutureBuilder(
                  future: g.store.history(q.id),
                  builder: (context, snapshot) {
                    if (snapshot.hasError) {
                      return const Text('Gagal membaca riwayat.');
                    }
                    if (!snapshot.hasData) {
                      return const LinearProgressIndicator();
                    }
                    return Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        for (final row in snapshot.data!)
                          Text(
                            '${q.stages[row["stage"] as int]} • ${row["passed"] == 1 ? "Tepat" : "Coba lagi"}',
                            style: small,
                          ),
                      ],
                    );
                  },
                ),
              ],
            ),
        ]),
        tiny,
      ],
      gap,
      NoteForm(g, 'journal${index + 1}', const [
        'Waktu aktual',
        'Capaian',
        'Kendala',
        'Target berikutnya',
      ]),
      gap,
      QuestButton(
        'Portofolio',
        () => visit(context, PortfolioScreen(g)),
        icon: Icons.folder_open,
      ),
    ]);
  }
}

class NoteForm extends StatefulWidget {
  final Campaign g;
  final String id;
  final List<String> labels;
  const NoteForm(this.g, this.id, this.labels, {super.key});
  @override
  State<NoteForm> createState() => _NoteFormState();
}

class _NoteFormState extends State<NoteForm> {
  late final fields = {
    for (final k in widget.labels)
      k: TextEditingController(text: widget.g.record(widget.id)[k]),
  };
  @override
  void dispose() {
    for (final c in fields.values) {
      c.dispose();
    }
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => Panel([
    for (final e in fields.entries) ...[
      TextField(
        controller: e.value,
        minLines: 2,
        maxLines: 6,
        decoration: InputDecoration(labelText: e.key),
      ),
      gap,
    ],
    QuestButton('Simpan catatan', () async {
      final ok = await widget.g.note(
        widget.id,
        fields.map((k, v) => MapEntry(k, v.text)),
      );
      if (context.mounted) {
        feedbackText(
          context,
          ok ? 'Catatan tersimpan.' : 'Gagal menyimpan. Coba lagi.',
        );
      }
    }, icon: Icons.save_outlined),
  ]);
}
