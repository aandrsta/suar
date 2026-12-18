import 'package:flutter/foundation.dart';

import '../../core/models/quest.dart';
import '../progress/progress_repository.dart';

class Campaign extends ChangeNotifier {
  final List<Chapter> chapters;
  final ProgressRepository store;
  Campaign(this.chapters, this.store);
  bool busy = false;
  bool failed = false;
  Json record(String id) => store.records[id] ?? {};
  int get xp => store.rewards.values.fold(0, (a, b) => a + b);
  int get level => 1 + xp ~/ 120;
  int get lights => chapters.where((c) => done(c.boss)).length;
  bool done(Quest q) => store.rewards.containsKey(q.id);
  String prerequisite(Quest q) => chapters
      .expand((c) => c.quests)
      .firstWhere((item) => item.id == q.requires)
      .alias;
  bool open(Quest q) =>
      done(q) || q.requires == null || store.rewards.containsKey(q.requires);
  int stage(Quest q) =>
      done(q) ? q.questions.length : record(q.id)['stage'] ?? 0;
  int attempts(Quest q) => record(q.id)['attempts'] ?? 0;
  bool passed(Quest q) => stage(q) == q.questions.length;
  bool get reduced => record('profile')['reduced'] == true;
  int get current => lights.clamp(0, chapters.length - 1);
  Quest? next(Chapter chapter) => chapter.quests
      .where((q) => !q.kind.optional && !done(q) && open(q))
      .firstOrNull;
  Future<bool> _commit(
    String id,
    Json values, {
    int? xp,
    bool? correct,
    int? step,
  }) async {
    if (busy) return false;
    busy = true;
    failed = false;
    notifyListeners();
    try {
      await store.write(
        id,
        {...record(id), ...values},
        xp: xp,
        passed: correct,
        stage: step,
      );
      return true;
    } catch (_) {
      failed = true;
      return false;
    } finally {
      busy = false;
      notifyListeners();
    }
  }

  Future<bool> note(String id, Json values) {
    if (!RegExp(r'^(profile|journal[1-8]|career|journalInterview[0-2])$')
        .hasMatch(id)) {
      throw ArgumentError(id);
    }
    return _commit(id, values);
  }

  Future<bool> answer(Quest q, String option) async {
    if (!open(q) || passed(q)) return false;
    final s = stage(q);
    final question = q.questions[s];
    if (option.trim().isEmpty ||
        (!question.input && !question.options.contains(option))) {
      return false;
    }
    final correct = question.matches(option);
    final finish = correct && s + 1 == q.questions.length;
    return _commit(
      q.id,
      {
        'stage': s + (correct ? 1 : 0),
        'attempts': attempts(q) + 1,
        'last': question.input
            ? (correct ? 'Isian tepat' : 'Isian belum tepat')
            : option,
        if (finish) 'quizVersion': 2,
      },
      xp: finish ? q.kind.xp : null,
      correct: correct,
      step: s,
    );
  }
}
