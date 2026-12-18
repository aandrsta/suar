import 'package:material_ui/material_ui.dart';
import 'package:url_launcher/url_launcher.dart';

import '../../core/models/quest.dart';
import '../../core/theme/app_theme.dart';

class ReadingLinks extends StatelessWidget {
  final Quest quest;
  const ReadingLinks(this.quest, {super.key});
  @override
  Widget build(BuildContext context) => Column(
    crossAxisAlignment: CrossAxisAlignment.stretch,
    children: [for (final entry in quest.reading) _Link(entry)],
  );
}

class WebReading extends StatelessWidget {
  const WebReading({super.key});
  @override
  Widget build(BuildContext context) => const _Link((
    'Playlist WPU • Tutorial Laravel 11',
    'https://www.youtube.com/playlist?list=PLFIM0718LjIW1Xb7cVj7LdAr32ATDQMdr',
  ));
}

class MoreReading extends StatelessWidget {
  const MoreReading({super.key});
  @override
  Widget build(BuildContext context) => const ExpansionTile(
    tilePadding: EdgeInsets.zero,
    title: Text('Referensi lanjutan', style: heading),
    expandedCrossAxisAlignment: CrossAxisAlignment.stretch,
    children: [
      _Link((
        'Docker Docs • Bulan 1–2, dari container sampai Compose',
        'https://docs.docker.com/get-started/',
      )),
      _Link((
        'Killercoda • Lab browser Linux, Docker, Terraform dan Kubernetes',
        'https://killercoda.com/',
      )),
      _Link((
        'roadmap.sh • Cari istilah dan jalur karier DevOps',
        'https://roadmap.sh/devops',
      )),
    ],
  );
}

class _Link extends StatelessWidget {
  final Pair entry;
  const _Link(this.entry);
  @override
  Widget build(BuildContext context) => TextButton.icon(
    style: TextButton.styleFrom(alignment: Alignment.centerLeft),
    onPressed: () async {
      try {
        if (await launchUrl(
          Uri.parse(entry.$2),
          mode: LaunchMode.externalApplication,
        )) {
          return;
        }
      } catch (_) {
        /* Display a selectable link when no browser can handle it. */
      }
      if (context.mounted) {
        showDialog<void>(
          context: context,
          builder: (_) => AlertDialog(
            title: const Text('Salin tautan'),
            content: SelectableText(entry.$2),
          ),
        );
      }
    },
    icon: const Icon(Icons.open_in_new, size: 18),
    label: Text(entry.$1),
  );
}
