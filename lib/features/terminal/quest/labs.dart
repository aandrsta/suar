import '../domain/shell_engine.dart';

const compatible = {'M1.1', 'M1.2', 'D1', 'B1', 'S1'};
const checker = '$project/scripts/check-file.sh';
const exercises = {
  'health': (
    'Lampu palsu',
    'Situs terlihat hidup, tetapi public/health berisi dua baris. Periksa isinya dan pulihkan tepat satu baris ok.',
    'cat -n public/health',
  ),
  'log': (
    'Kapal tersesat',
    'Cari semua respons berstatus 404 dalam access.log. Simpan baris lengkap sesuai urutannya di notes/gagal.txt.',
    'cat access.log',
  ),
  'unique': (
    'Daftar jaga',
    'Buat notes/jaga.txt berisi nama dari crew.txt dalam urutan alfabet, satu nama per baris, tanpa duplikat.',
    'cat crew.txt',
  ),
};

Workspace initial(String space) {
  final w = Workspace.fresh();
  void file(String p, String? body) =>
      w.files['$home/$p'] = [body, body == null ? 493 : 420];
  switch (space) {
    case 'health':
      file('public', null);
      file('public/health', 'ok\nrusak\n');
    case 'log':
      file(
        'access.log',
        '07:00 GET / 200\n07:01 GET /peta 404\n07:02 GET /404 200\n07:03 GET /rute 404\n',
      );
    case 'unique':
      file('crew.txt', 'Sela\nAru\nNila\nAru\n');
  }
  return w;
}

typedef Checks = Map<String, bool>;
List<String> lines(String? s) => s == null
    ? []
    : s.replaceAll('\r\n', '\n').replaceFirst(RegExp(r'\n$'), '').split('\n');
bool same(String? text, String expected) => lines(text).join('\n') == expected;

Checks inspect(String id, Workspace w) {
  String? read(String p) => w.read('$project/$p');
  final log = lines(read('watch.log'))
      .map((l) => l.trim().replaceAll(RegExp(r'\s+'), ' '))
      .toList();
  switch (id) {
    case 'health':
      return {
        'public/health berisi satu baris ok': same(
          w.read('$home/public/health'),
          'ok',
        ),
      };
    case 'log':
      return {
        'Hanya dua baris berstatus 404 di notes/gagal.txt': same(
          w.read('$home/notes/gagal.txt'),
          '07:01 GET /peta 404\n07:03 GET /rute 404',
        ),
      };
    case 'unique':
      return {
        'Nama unik terurut di notes/jaga.txt': same(
          w.read('$home/notes/jaga.txt'),
          'Aru\nNila\nSela',
        ),
      };
    case 'M1.1':
      return {
        'Folder ~/projects/devops-notes-api': w.directory(project),
        'watch.log memuat kedua catatan piket sesuai materi':
            log.join('\n') ==
            '07:10 GET /health 200\n07:11 GET /index.html 404',
        'Tepat satu respons 404 di akhir baris':
            log.where((l) => l.endsWith(' 404')).length == 1,
        for (final p in ['public', 'scripts', 'notes'])
          'Folder $p': w.directory('$project/$p'),
        'public/health berisi satu baris ok': same(read('public/health'), 'ok'),
        'public/index.html memuat judul Rute Nara — v1': same(
          read('public/index.html'),
          '<h1>Rute Nara — v1</h1>',
        ),
      };
    case 'S1':
      return {
        'Nara dan Sela di notes/tiba.txt': same(
          read('notes/tiba.txt'),
          'Nara\nSela',
        ),
        'Hanya peringatan Aru di notes/peringatan.txt': same(
          read('notes/peringatan.txt'),
          'Terlambat: Aru',
        ),
      };
    case 'M1.2':
    case 'D1':
    case 'B1':
      return {
        'Skrip scripts/check-file.sh': w.read(checker) != null,
        if (id == 'M1.2')
          'Izin eksekusi pemilik (chmod u+x)': w.executable(checker),
        'public/health valid': same(read('public/health'), 'ok'),
        'notes/bad ada dan rusak':
            read('notes/bad') != null && !same(read('notes/bad'), 'ok'),
        if (id == 'D1') ...{
          'Salinan notes/data uji': same(read('notes/data uji'), 'ok'),
          'Dua baris di notes/double': same(read('notes/double'), 'ok\nok'),
          'notes/hilang tidak ada': !w.files.containsKey(
            '$project/notes/hilang',
          ),
        },
        if (id == 'B1')
          'Catatan di notes/01.md (tinjau alasan sendiri)':
              read('notes/01.md')?.trim().isNotEmpty == true,
      };
    default:
      return {};
  }
}

// Run each check on a disposable copy. A test script may modify the entire
// virtual filesystem without affecting the next case or the user's snapshot.
Future<Checks> probe(Workspace w, ShellEngine engine) async {
  final result = <String, bool>{};
  for (final (path, expected) in [
    ('public/health', 0),
    ('notes/bad', 1),
    ('notes/data uji', 0),
    ('notes/double', 1),
    ('notes/hilang', 1),
  ]) {
    final files = {
      ...w.files,
      '$project/notes/data uji': ['ok\n', 420],
      '$project/notes/double': ['ok\nok\n', 420],
    }..remove('$project/notes/hilang');
    final copy = Workspace({...w.state, 'files': files});
    final r = await engine.run(
      copy,
      'cd $project && bash scripts/check-file.sh "$path"',
    );
    result['$path menghasilkan status $expected'] =
        r.code == expected && r.next != null;
    if (r.code >= 124) break;
  }
  return result;
}
