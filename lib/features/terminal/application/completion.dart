import '../domain/shell_engine.dart';

List<String> complete(Workspace w, String input) {
  final token =
      RegExp(r'''(?:\\.|[^\s|;&<>\\])+$''').firstMatch(input)?.group(0) ?? '';
  final prefix = input.substring(0, input.length - token.length);
  if (!token.contains('/') &&
      (prefix.trim().isEmpty || RegExp(r'[|;&]\s*$').hasMatch(prefix))) {
    final matches = commands.split(' ').where((c) => c.startsWith(token));
    if (matches.isNotEmpty) return matches.map((c) => '$prefix$c ').toList();
  }
  final plain = token.replaceAll(r'\ ', ' ');
  final slash = plain.lastIndexOf('/') + 1;
  final base = plain.substring(0, slash);
  final path = base.startsWith('/')
      ? base
      : base.startsWith('~/')
      ? base.replaceFirst('~', home)
      : '${w.cwd}/$base';
  final parts = <String>[];
  for (final s in path.split('/')) {
    if (s == '..') {
      if (parts.isNotEmpty) parts.removeLast();
    } else if (s.isNotEmpty && s != '.') {
      parts.add(s);
    }
  }
  final root = parts.isEmpty ? '/' : '/${parts.join('/')}/';
  final results = <String>[];
  for (final file in w.files.keys) {
    if (!file.startsWith(root + plain.substring(slash)) || file == root) {
      continue;
    }
    final name = file.substring(root.length);
    if (name.contains('/')) continue;
    final escaped = (base + name).replaceAllMapped(
      RegExp(r'''[^\w/.\-~]'''),
      (m) => '\\${m[0]}',
    );
    results.add('$prefix$escaped${w.directory(file) ? '/' : ' '}');
  }
  return results..sort();
}
