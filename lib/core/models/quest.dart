typedef Json = Map<String, dynamic>;

String field(Json data, String key) {
  final v = data[key];
  if (v is! String || v.trim().isEmpty) {
    throw FormatException('Kolom kosong $key');
  }
  return v;
}

class Question {
  final bool input;
  bool matches(String value) => value.trim() == correct;
  final String prompt, correct, wrong, why;
  Question(Json j)
    : input = j['input'] == true,
      prompt = field(j, 'prompt'),
      correct = field(j, 'correct'),
      wrong = field(j, 'wrong'),
      why = field(j, 'why') {
    if (correct == wrong) throw const FormatException('Pilihan identik');
  }
  List<String> get options => (prompt.codeUnits.fold(0, (a, b) => a + b).isEven)
      ? [correct, wrong]
      : [wrong, correct];
}

enum Kind {
  main('M', 'Main quest', 20),
  dungeon('D', 'Dungeon', 30),
  boss('B', 'Boss', 50),
  bounty('T', 'Bounty', 15),
  side('S', 'Side quest', 15);

  final String prefix, label;
  final int xp;
  const Kind(this.prefix, this.label, this.xp);
  bool get optional => this == Kind.side || this == Kind.bounty;
}

typedef Pair = (String, String);
List<Pair> pairs(Json data, String name) {
  final values = <Pair>[];
  for (final item in data[name]) {
    if (item is! List ||
        item.length != 2 ||
        item.any((e) => e is! String || e.trim().isEmpty)) {
      throw FormatException('Isi tidak valid: $name');
    }
    values.add((item.first as String, item.last as String));
  }
  if (values.isEmpty) throw FormatException('Materi kosong: $name');
  return values;
}

class Quest {
  final String? topic, practice;
  final String? verify, diagnose;
  final String alias, goal;
  final List<Pair> guide, commands, reading;
  final String id, title, lesson, example, lab;
  final String? requires;
  final int minutes;
  final List<Question> questions;
  final Kind kind;
  Quest(Json j)
    : topic = j.containsKey('topic') ? field(j, 'topic') : null,
      verify = j.containsKey('verify') ? field(j, 'verify') : null,
      diagnose = j.containsKey('diagnose') ? field(j, 'diagnose') : null,
      practice = j.containsKey('topic') ? field(j, 'practice') : null,
      alias = field(j, 'alias'),
      goal = field(j, 'goal'),
      guide = pairs(j, 'guide'),
      commands = pairs(j, 'commands'),
      reading = pairs(j, 'reading'),
      id = field(j, 'id'),
      title = field(j, 'title'),
      lesson = field(j, 'lesson'),
      example = field(j, 'example'),
      lab = field(j, 'lab'),
      requires = j['requires'],
      minutes = j['minutes'],
      kind = Kind.values.singleWhere(
        (k) => field(j, 'id').startsWith(k.prefix),
      ),
      questions = [for (final q in j['questions']) Question(q)] {
    if (minutes <= 0 ||
        (kind == Kind.main && (verify == null || diagnose == null)) ||
        questions.isEmpty ||
        questions.length != stages.length ||
        reading.any((entry) => Uri.parse(entry.$2).scheme != 'https')) {
      throw FormatException('Tahap salah $id');
    }
  }
  List<String> get stages => switch (kind) {
    Kind.boss => ['Diagnosis', 'Tindakan', 'Verifikasi', 'Hasil lab'],
    Kind.dungeon => ['Prediksi', 'Percobaan', 'Interpretasi', 'Hasil lab'],
    _ => [for (final item in questions) item.input ? 'Hasil lab' : 'Pemahaman'],
  };
}

class Chapter {
  final String place, topic, story, ending, source, tools, setup;
  final List<Quest> quests;
  Chapter(Json j)
    : place = field(j, 'place'),
      topic = field(j, 'topic'),
      story = field(j, 'story'),
      ending = field(j, 'ending'),
      source = field(j, 'source'),
      tools = field(j, 'tools'),
      setup = field(j, 'setup'),
      quests = [for (final q in j['quests']) Quest(q)] {
    if (j['version'] != 2) throw const FormatException('Versi konten salah');
  }
  Quest get boss => quests.firstWhere((q) => q.kind == Kind.boss);
}
