import 'dart:convert';

import 'package:flutter/services.dart';

import '../../core/models/quest.dart';

Future<List<Chapter>> loadCampaign() async {
  final chapters = <Chapter>[];
  for (var i = 1; i <= 8; i++) {
    final raw = await rootBundle.loadString('assets/campaign/0$i.json');
    chapters.add(Chapter(jsonDecode(raw.replaceFirst('\ufeff', ''))));
  }
  validateCampaign(chapters);
  return chapters;
}

void validateCampaign(List<Chapter> chapters) {
  final seen = <String>{};
  for (final (index, c) in chapters.indexed) {
    final n = index + 1;
    final expected = {
      'M$n.1': index == 0 ? null : 'B$index',
      'M$n.2': 'M$n.1',
      if (n == 1) 'M1.3': 'M1.2',
      if (n == 2) 'S2.1': 'M2.1',
      if (n == 5) 'T5.1': 'M2.1',
      'D$n': n == 1 ? 'M1.3' : 'M$n.2',
      'B$n': 'D$n',
      'S$n': 'M$n.2',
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
