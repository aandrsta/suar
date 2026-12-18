import 'package:material_ui/material_ui.dart';

import '../../core/theme/app_theme.dart';
import '../campaign/learning_path.dart';

class PathPicker extends StatelessWidget {
  final LearningPath path;
  final ValueChanged<LearningPath>? onChanged;
  const PathPicker(this.path, {required this.onChanged, super.key});

  @override
  Widget build(BuildContext context) => Column(
    crossAxisAlignment: CrossAxisAlignment.stretch,
    children: [
      const Text('JALUR BELAJAR', style: tagStyle),
      tiny,
      Wrap(
        spacing: 10,
        runSpacing: 4,
        children: [
          for (final item in LearningPath.values)
            ChoiceChip(
              label: Text(item.label),
              selected: item == path,
              onSelected: onChanged == null
                  ? null
                  : (selected) {
                      if (selected) onChanged!(item);
                    },
            ),
        ],
      ),
      tiny,
      Text('${path.subjects} • ${path.chapterCount} bab', style: small),
    ],
  );
}
