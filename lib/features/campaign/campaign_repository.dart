import 'dart:convert';

import 'package:flutter/services.dart';

import '../../core/models/quest.dart';
import 'learning_path.dart';

Future<Map<LearningPath, List<Chapter>>> loadPaths() async => {
  for (final path in LearningPath.values) path: await loadCampaign(path),
};

Future<List<Chapter>> loadCampaign([
  LearningPath path = LearningPath.devops,
]) async {
  final chapters = <Chapter>[];
  for (var i = 1; i <= path.chapterCount; i++) {
    final raw = await rootBundle.loadString('assets/${path.folder}/0$i.json');
    chapters.add(Chapter(jsonDecode(raw.replaceFirst('\ufeff', ''))));
  }
  validateCampaign(chapters, path);
  return chapters;
}

void validateCampaign(
  List<Chapter> chapters, [
  LearningPath path = LearningPath.devops,
]) {
  if (chapters.length != path.chapterCount) {
    throw const FormatException('Jumlah bab tidak sesuai');
  }
  final seen = <String>{};
  for (final (index, c) in chapters.indexed) {
    final n = index + 1;
    final devops = path == LearningPath.devops;
    final third = devops ? n == 1 : n == 4;
    final expected = {
      'M$n.1': index == 0 ? null : 'B$index',
      'M$n.2': 'M$n.1',
      if (third) 'M$n.3': 'M$n.2',
      if (devops && n == 2) 'S2.1': 'M2.1',
      if (devops && n == 5) 'T5.1': 'M2.1',
      'D$n': third ? 'M$n.3' : 'M$n.2',
      'B$n': 'D$n',
      if (devops) 'S$n': 'M$n.2',
    };
    for (final q in c.quests) {
      if (!expected.containsKey(q.id) ||
          expected.remove(q.id) != q.requires ||
          (q.requires != null && !seen.contains(q.requires)) ||
          !seen.add(q.id)) {
        throw FormatException('Urutan quest tidak valid ${q.id}');
      }
    }
    if (expected.isNotEmpty) throw FormatException('Bab $n belum lengkap');
  }
}
