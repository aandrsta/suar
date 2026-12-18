import 'package:flutter/services.dart';
import 'package:material_ui/material_ui.dart';

import '../../core/theme/app_theme.dart';
import '../../core/widgets/quest_button.dart';
import '../campaign/campaign_controller.dart';
import 'journal_screen.dart';

String summary(Campaign g) {
  final out = StringBuffer(
    'Suar • ${g.path.label} • Progres belajar (praktik belum diverifikasi)\n',
  );
  for (final (i, c) in g.chapters.indexed) {
    out.writeln('\n${i + 1}. ${c.topic}');
    for (final q in c.quests.where(g.done)) {
      final row = g.record(q.id);
      if (row['ciMode'] != null) out.writeln('CI • ${row["ciMode"]}');
      out.writeln(
        '${q.title} — ${row["quizVersion"] == 2 ? "Kuis lulus" : "Selesai sebelumnya"}',
      );
      for (final key in ['artifact', 'result', 'reason']) {
        if (row[key] != null) out.writeln(row[key]);
      }
    }
    if (!g.done(c.boss)) out.writeln('Bab belum selesai');
    g.record('journal${i + 1}').forEach((k, v) => out.writeln('$k • $v'));
  }
  return out.toString();
}

class PortfolioScreen extends StatefulWidget {
  final Campaign g;
  const PortfolioScreen(this.g, {super.key});
  @override
  State<PortfolioScreen> createState() => _PortfolioState();
}

class _PortfolioState extends State<PortfolioScreen> {
  static const devopsPrompts = [
    'Mengapa health hijau meski rute salah?',
    'Apa bukti yang mendukung rollback?',
    'Bagaimana mencegah insiden berulang?',
  ];
  int turn = 0;
  @override
  Widget build(BuildContext context) {
    final g = widget.g;
    final prompts = g.isWeb
        ? const [
            'Bagaimana sebuah URL berubah menjadi halaman Blade?',
            'Bagaimana kamu membuktikan masalah N+1 sudah teratasi?',
            'Bagaimana menjaga filter saat berpindah halaman?',
          ]
        : devopsPrompts;
    final text = summary(g);
    return PageBody('Portofolio', [
      Text('${g.lights} / ${g.chapters.length} bab selesai', style: titleStyle),
      tiny,
      const Text(
        'Pratinjau catatan pribadi. Periksa data sensitif sebelum berbagi.',
        style: small,
      ),
      gap,
      Panel([
        SelectableText(text),
        gap,
        QuestButton('Salin ringkasan', () async {
          await Clipboard.setData(ClipboardData(text: text));
          if (context.mounted) feedbackText(context, 'Ringkasan disalin.');
        }, icon: Icons.copy),
      ]),
      gap,
      if (g.lights == g.chapters.length) ...[
        const Text('Ujian guild junior', style: titleStyle),
        gap,
        Text(
          g.isWeb
              ? 'Demo Kabar Nara • Siapkan basis data latihan, isi berita dari seeder, lalu tunjukkan pencarian dan perpindahan halaman. Catat cara menjalankan proyek di README.'
              : 'Pekan 9 • Serah terima piket\nUlangi setup bersih 90 menit, perbaiki README 60 menit, demo insiden 60 menit dan evaluasi 30 menit. Minta orang lain mengikuti panduan rilis dan rollback.',
        ),
        gap,
        const Text(
          'Sidang guild\nPilih dua lowongan 45 menit, petakan bukti 75 menit, tulis dua poin CV 45 menit dan wawancara 75 menit. Pilih maksimal dua hal untuk dilatih lagi.',
        ),
        gap,
        NoteForm(g, 'career', const [
          'Hasil demo',
          'Lowongan dan bukti',
          'Poin CV',
          'Dua prioritas',
        ]),
        gap,
        Text(prompts[turn]),
        tiny,
        NoteForm(g, 'journalInterview$turn', const [
          'Jawaban wawancara',
        ], key: ValueKey(turn)),
        tiny,
        TextButton(
          onPressed: () => setState(() => turn = (turn + 1) % prompts.length),
          child: const Text('Pertanyaan berikutnya'),
        ),
      ] else
        const Text('Ujian guild terbuka setelah semua suar menyala.'),
    ]);
  }
}
