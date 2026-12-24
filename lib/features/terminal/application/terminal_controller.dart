import 'dart:async';

import 'package:flutter/foundation.dart';

import '../domain/shell_engine.dart';
import '../data/workspace_repository.dart';
import '../data/web_engine.dart';
import '../quest/labs.dart';

enum Tone { prompt, output, error, hint }

typedef Entry = (String, Tone);

class TerminalController extends ChangeNotifier {
  final String id;
  final ShellEngine engine;
  final WorkspaceRepository? repository;
  TerminalController(this.id, {ShellEngine? runtime, this.repository})
    : engine = runtime ?? (id == 'vm' ? LinuxVmEngine() : VirtualShellEngine());

  bool get linux => id == 'vm';
  String get space => compatible.contains(id) ? 'campaign' : id;
  late Workspace workspace;
  WorkspaceRepository? _store;
  bool busy = false, ready = false, failed = false, _closed = false;
  final entries = <Entry>[];
  Checks checks = {};
  int _length = 0;
  String get prompt =>
      linux ? r'penjaga@nara $' : 'penjaga@nara:${workspace.shortPath}\$';
  void _refresh() {
    if (!_closed) notifyListeners();
  }

  Future<void> load() async {
    try {
      if (!linux) {
        _store = repository ?? await WorkspaceRepository.open();
      }
      workspace =
          await _store?.read(space, seed: () => initial(space)) ??
          Workspace.fresh();
      ready = true;
      checks = inspect(id, workspace);
      add(
        linux
            ? 'Linux x86 • Sesi sementara. Boot pertama hingga 4 menit. Ctrl+C menghapus sesi. Coba uname -r, git --version atau python3 -c "print(42)".'
            : exercises[id]?.$2 ??
                  (compatible.contains(id)
                      ? 'Buka Objektif untuk membaca materi dan memasukkan contoh.'
                      : 'Ketik help untuk bantuan. Buka menu untuk latihan mandiri atau Linux VM. Jangan masukkan rahasia.'),
        Tone.hint,
      );
    } catch (_) {
      failed = true;
    }
    _refresh();
  }

  void add(String text, [Tone tone = Tone.output]) {
    if (text.isEmpty) return;
    entries.add((text.replaceFirst(RegExp(r'\n$'), ''), tone));
    _length += entries.last.$1.length;
    while (entries.length > 160 || _length > 65536) {
      _length -= entries.removeAt(0).$1.length;
    }
    _refresh();
  }

  void clear() {
    entries.clear();
    _length = 0;
    _refresh();
  }

  Future<void> cancel() => engine.stop();
  Future<void> reset() async {
    if (busy) return;
    busy = true;
    _refresh();
    try {
      await engine.stop();
      final next = initial(space);
      await _store?.save(space, next);
      workspace = next;
      checks = inspect(id, workspace);
      clear();
      add('Ruang kerja direset.', Tone.hint);
    } catch (_) {
      add('Reset gagal. Coba lagi.', Tone.error);
    } finally {
      busy = false;
      _refresh();
    }
  }

  Future<ShellResult> execute(String command, {Json? operation}) async {
    if (busy || !ready) return const ShellResult('', 'Sesi sibuk.', 125);
    busy = true;
    _refresh();
    try {
      final cmd = command.trim();
      if (operation == null) add('$prompt $command', Tone.prompt);
      final local = switch (cmd) {
        'history' =>
          workspace.history.indexed
              .map((e) => '${e.$1 + 1}  ${e.$2}')
              .join('\n'),
        'clear' => '',
        'help' =>
          linux
              ? 'uname -r • git init -b main • python3 -c "print(42)"\nGunakan perintah noninteraktif. File hilang ketika VM berhenti.'
              : '$commands\nedit "nama berkas" membuka editor. Tab melengkapi nama. Ctrl+C berhenti, Ctrl+L bersihkan. Gunakan menu untuk VM Git dan Python.',
        _ => null,
      };
      final r = local == null
          ? await engine.run(workspace, command, operation: operation)
          : ShellResult(local, '', 0, clear: cmd == 'clear');
      if (_closed) return r;
      final next = workspace.updated(
        r.next ?? {...workspace.state, 'status': r.code},
        operation == null ? command : null,
      );
      if (!linux) {
        await _store!.save(space, next, previous: workspace);
      }
      workspace = next;
      if (r.clear) clear();
      add(r.out);
      add(r.err, Tone.error);
      if (r.code != 0 && r.err.isEmpty) add('Status ${r.code}', Tone.error);
      if (linux && r.err.isNotEmpty && [124, 125, 130].contains(r.code)) {
        await engine.stop();
        add('VM dihentikan. Perintah berikutnya memulai sesi baru.', Tone.hint);
      }
      if (!_closed && r.code != 130) {
        await _evaluate(false);
      }
      return r;
    } catch (_) {
      const error = 'Gagal menyimpan. Perubahan dibatalkan.';
      add(error, Tone.error);
      return const ShellResult('', error, 125);
    } finally {
      busy = false;
      _refresh();
    }
  }

  Future<void> check() async {
    if (busy) return;
    busy = true;
    _refresh();
    try {
      await _evaluate(true);
    } finally {
      busy = false;
      _refresh();
    }
  }

  Future<void> _evaluate(bool manual) async {
    final old = checks;
    checks = inspect(id, workspace);
    if (checks.isEmpty) return;
    if ({'M1.2', 'D1', 'B1'}.contains(id) && checks.values.every((v) => v)) {
      checks.addAll(await probe(workspace, engine));
    }
    if (manual || !mapEquals(old, checks)) {
      final missing = checks.keys.where((k) => !checks[k]!);
      if (missing.isEmpty) {
        add('Praktik berhasil. Kuis dan XP tetap terpisah.', Tone.hint);
      } else if (manual) {
        for (final k in missing) {
          add('Periksa • $k', Tone.error);
        }
      } else {
        add(
          '${checks.length - missing.length}/${checks.length} • Periksa ${missing.first}',
          Tone.hint,
        );
      }
    }
  }

  @override
  void dispose() {
    _closed = true;
    unawaited(engine.stop());
    super.dispose();
  }
}
