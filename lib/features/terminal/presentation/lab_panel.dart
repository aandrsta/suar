import 'package:material_ui/material_ui.dart';

import '../../../core/models/quest.dart' show Quest;
import '../../../core/theme/app_theme.dart';
import '../application/terminal_controller.dart';
import '../quest/labs.dart';

class LabPanel extends StatelessWidget {
  final TerminalController session;
  final Quest? quest;
  final void Function(String, bool) insert;
  const LabPanel(this.session, this.quest, this.insert, {super.key});

  @override
  Widget build(BuildContext context) {
    final q = quest;
    final task = exercises[session.id];
    final blocks = q?.example.split('\n\n') ?? [task!.$3];
    return SafeArea(
      child: SingleChildScrollView(
        padding: pad,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          mainAxisSize: MainAxisSize.min,
          children: [
            Text(q?.title ?? task!.$1, style: titleStyle),
            tiny,
            Text(q?.goal ?? task!.$2),
            if (q != null) ...[
              if (q.id != 'M1.1')
                TextButton(
                  onPressed: () =>
                      insert('cd ~/projects/devops-notes-api', false),
                  child: const Text('Masukkan cd ke folder MQ-1'),
                ),
              ExpansionTile(
                title: const Text('Materi'),
                tilePadding: EdgeInsets.zero,
                expandedCrossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  Text(q.lesson),
                  gap,
                  for (final (title, body) in q.guide) ...[
                    Text(title, style: heading),
                    Text(body),
                    gap,
                  ],
                  if (q.id != 'M1.1') Text(q.lab),
                  if (q.diagnose != null) Text(q.diagnose!, style: small),
                ],
              ),
            ],
            gap,
            const Text('OBJEKTIF', style: tagStyle),
            tiny,
            for (final item in session.checks.entries)
              Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Icon(
                    item.value
                        ? Icons.check_circle_outline
                        : Icons.radio_button_unchecked,
                    color: item.value ? mint : muted,
                    size: 18,
                  ),
                  const SizedBox(width: 8),
                  Expanded(child: Text(item.key, style: small)),
                ],
              ),
            gap,
            const Text('CONTOH', style: tagStyle),
            for (final (i, block) in blocks.indexed) ...[
              tiny,
              SelectableText(block, style: codeStyle),
              OutlinedButton(
                onPressed: () => insert(block, q?.id == 'M1.2' && i == 0),
                child: Text(
                  q?.id == 'M1.2' && i == 0
                      ? 'Buka contoh di editor'
                      : 'Masukkan bagian ${i + 1}',
                ),
              ),
            ],
            if (q?.id == 'B1')
              TextButton(
                onPressed: () => insert('edit notes/01.md', false),
                child: const Text('Siapkan catatan'),
              ),
            TextButton(
              onPressed: () => Navigator.pop(context),
              child: const Text('Tutup panel'),
            ),
          ],
        ),
      ),
    );
  }
}
