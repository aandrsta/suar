import 'package:material_ui/material_ui.dart';
import 'package:flutter/services.dart';

import '../../core/models/quest.dart';
import '../../core/router.dart';
import '../terminal/presentation/terminal_screen.dart';
import '../terminal/quest/labs.dart';
import '../../core/theme/app_theme.dart';
import '../../core/widgets/quest_button.dart';

class LabCard extends StatelessWidget {
  final bool web;
  final Chapter chapter;
  final Quest q;
  const LabCard(this.chapter, this.q, {required this.web, super.key});

  @override
  Widget build(BuildContext context) => Column(
    crossAxisAlignment: CrossAxisAlignment.stretch,
    children: [
      Panel([
        const Text('MISI', style: tagStyle),
        tiny,
        Text(q.goal, style: heading),
        tiny,
        Text(q.lesson),
        if (!web && compatible.contains(q.id)) ...[
          gap,
          QuestButton(
            'Buka di Suar To Go',
            () => visit(context, TerminalScreen(quest: q)),
            icon: Icons.terminal,
          ),
          tiny,
          const Text(
            'Lab offline • File kampanye tersimpan. Kuis tetap menentukan XP.',
            style: small,
          ),
        ],
      ]),
      gap,
      Panel([
        const Text('PELAJARAN', style: tagStyle),
        tiny,
        for (final (i, (name, body)) in q.guide.indexed)
          ExpansionTile(
            shape: const Border(),
            tilePadding: EdgeInsets.zero,
            initiallyExpanded: i == 0,
            title: Text('${i + 1}. $name', style: heading),
            expandedCrossAxisAlignment: CrossAxisAlignment.stretch,
            children: [SelectableText(body), gap],
          ),
      ]),
      gap,
      Panel([
        ExpansionTile(
          tilePadding: EdgeInsets.zero,
          title: Text(
            '${web ? "Kode dan perintah" : "Perintah"} (${q.commands.length})',
            style: heading,
          ),
          expandedCrossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            for (final (command, meaning) in q.commands) ...[
              SelectableText(command, style: codeStyle),
              tiny,
              Text(meaning, style: small),
              gap,
            ],
          ],
        ),
        Text(web ? 'LAB WEB' : 'LAB LINUX', style: tagStyle),
        tiny,
        Text(q.lab),
        gap,
        Text(switch (q.alias) {
          'SQ-1' => 'Alat • OpenSSH dan akun GitHub untuk uji koneksi. Kuis bisa dikerjakan offline.',
          'BOUNTY-1' => 'Alat • Editor teks. Tidak perlu menjalankan CI atau memasang Docker.',
          _ => 'Alat • ${chapter.tools}\n${chapter.setup}',
        }, style: small),
        tiny,
        const Text(
          'Jalankan satu bagian setiap kali. Cek hasilnya sebelum lanjut.',
          style: small,
        ),
        tiny,
        for (final (i, block) in q.example.split('\n\n').indexed) ...[
          Container(
            color: ink,
            padding: pad,
            child: SingleChildScrollView(
              scrollDirection: Axis.horizontal,
              child: SelectableText(block, style: codeStyle),
            ),
          ),
          TextButton.icon(
            icon: const Icon(Icons.copy),
            label: Text(
              q.example.contains('\n\n')
                  ? 'Salin bagian ${i + 1}'
                  : 'Salin contoh',
            ),
            onPressed: () async {
              await Clipboard.setData(ClipboardData(text: block));
              if (context.mounted) {
                feedbackText(
                  context,
                  'Contoh disalin. Periksa setiap baris sebelum dipakai.',
                );
              }
            },
          ),
        ],
      ]),
      if (q.verify != null) ...[
        gap,
        Panel([
          const Text('CEK HASIL', style: tagStyle),
          tiny,
          Text(q.verify!),
          if (q.diagnose != null)
            ExpansionTile(
              tilePadding: EdgeInsets.zero,
              title: const Text('Hasilmu berbeda?', style: heading),
              children: [SelectableText(q.diagnose!), tiny],
            ),
        ], border: mint),
      ],
    ],
  );
}
