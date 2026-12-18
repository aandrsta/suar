import 'package:material_ui/material_ui.dart';

import '../../core/brand.dart';
import '../../core/widgets/sea.dart';
import '../../core/theme/app_theme.dart';
import '../../core/widgets/quest_button.dart';
import '../campaign/campaign_controller.dart';

class Profile extends StatefulWidget {
  final Campaign g;
  const Profile(this.g, {super.key});
  @override
  State<Profile> createState() => _ProfileState();
}

class _ProfileState extends State<Profile> {
  static const choices = {
    'Linux': ['Pengguna harian', 'Baru mulai', 'Terbiasa Bash'],
    'Git': ['Commit dan push', 'Baru mulai', 'Branch dan merge'],
    'Perangkat': ['Laptop Linux', 'WSL', 'Belum ada laptop'],
    'Waktu per pekan': ['4 jam', '1–2 jam', '6–8 jam'],
  };
  late final settings = {
    for (final e in choices.entries)
      e.key: widget.g.record('profile')[e.key] as String? ?? e.value.first,
  };
  late bool reduced = widget.g.reduced;
  @override
  Widget build(BuildContext context) {
    final g = widget.g;
    final first = g.record('profile').isEmpty;
    return PageBody(first ? appName : 'Profil penjaga', [
      const Sea(1, lit: false, reduced: true),
      gap,
      const Text('KEPULAUAN NARA', style: tagStyle),
      tiny,
      const Text('Penjaga Delapan Suar', style: titleStyle),
      tiny,
      const Text(
        'Delapan mercusuar padam. Di ruang jaga, semua lampu indikator masih hijau. Nila menunggumu di dermaga.',
      ),
      gap,
      Panel([
        for (final e in choices.entries) ...[
          DropdownButtonFormField<String>(
            initialValue: settings[e.key],
            isExpanded: true,
            decoration: InputDecoration(labelText: e.key),
            items: [
              for (final v in e.value)
                DropdownMenuItem(value: v, child: Text(v)),
            ],
            onChanged: (v) => setState(() => settings[e.key] = v!),
          ),
          gap,
        ],
        SwitchListTile(
          contentPadding: EdgeInsets.zero,
          title: const Text('Minim gerak'),
          value: reduced,
          onChanged: (v) => setState(() => reduced = v),
        ),
        Text(
          settings['Perangkat'] == 'Belum ada laptop'
              ? 'Kuis bisa dicoba di HP. Untuk praktik, gunakan terminal Linux atau lab browser.'
              : 'Gunakan data dummy di repo latihan. Progres hanya tersimpan di perangkat ini.',
          style: small,
        ),
        gap,
        QuestButton(first ? 'Mulai petualangan' : 'Simpan profil', () async {
          final saved = await g.note('profile', {
            ...settings,
            'reduced': reduced,
          });
          if (!context.mounted) return;
          if (!saved) {
            feedbackText(context, 'Gagal menyimpan profil. Coba lagi.');
          } else if (!first) {
            Navigator.pop(context);
          }
        }),
      ]),
    ]);
  }
}
