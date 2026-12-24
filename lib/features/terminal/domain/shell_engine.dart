import 'dart:convert';

typedef Json = Map<String, dynamic>;
const home = '/home/penjaga';
const project = '$home/projects/devops-notes-api';
const commands =
    'pwd ls cd mkdir touch cp mv rm rmdir find cat echo printf grep head tail wc sort uniq cut clear history export unset env help exit awk sed chmod test bash sh true false sleep tr tee seq edit';

class Workspace {
  final Json state;
  final List<String> history;
  Workspace(this.state, [this.history = const []]);
  factory Workspace.fresh() => Workspace({
    'cwd': home,
    'status': 0,
    'env': {
      'HOME': home,
      'PWD': home,
      'USER': 'penjaga',
      'HOSTNAME': 'nara',
      'PATH': '/usr/bin:/bin',
    },
    'files': <String, dynamic>{
      for (final p in [
        '/',
        '/home',
        home,
        '$home/projects',
        '$home/notes',
        '/tmp',
      ])
        p: [null, 493],
    },
  });
  Json get files => state['files'];
  String get cwd => state['cwd'];
  bool directory(String p) => files.containsKey(p) && files[p][0] == null;
  String? read(String p) => files[p]?[0];
  bool executable(String p) => ((files[p]?[1] as int? ?? 0) & 64) != 0;
  String get shortPath => cwd == home
      ? '~'
      : cwd.startsWith('$home/')
      ? cwd.replaceFirst(home, '~')
      : cwd;
  Workspace updated(Json next, String? command) {
    final recent = [...history, ?command];
    while (recent.length > 80 ||
        recent.fold<int>(0, (n, e) => n + e.length) > 32768) {
      recent.removeAt(0);
    }
    return Workspace(next, recent);
  }

  String encode() => jsonEncode({'state': state, 'history': history});
  factory Workspace.decode(String source) {
    final j = jsonDecode(source);
    final w = Workspace(j['state'], List<String>.from(j['history']));
    w.validate();
    return w;
  }
  void validate() {
    if (files.length > 256 ||
        !directory('/') ||
        !directory(cwd) ||
        state['env'] is! Map ||
        jsonEncode(state['env']).length > 16384 ||
        (state['env'] as Map).values.any((v) => v is! String) ||
        state['status'] is! int ||
        history.length > 80 ||
        history.fold<int>(0, (n, e) => n + e.length) > 32768) {
      throw const FormatException('Sesi rusak');
    }
    int total = 0;
    for (final path in files.keys) {
      final bytes = utf8.encode(read(path) ?? '').length;
      if (!path.startsWith('/') ||
          path.length > 512 ||
          bytes > 65536 ||
          (total += bytes) > 524288 ||
          files[path][1] is! int) {
        throw const FormatException('Batas ruang kerja');
      }
    }
  }
}

class ShellResult {
  final String out, err;
  final int code;
  final Json? next;
  final String? edit;
  final bool clear;
  const ShellResult(
    this.out,
    this.err,
    this.code, {
    this.next,
    this.edit,
    this.clear = false,
  });
}

abstract interface class ShellEngine {
  Future<ShellResult> run(
    Workspace workspace,
    String command, {
    Json? operation,
  });
  Future<void> stop();
}
