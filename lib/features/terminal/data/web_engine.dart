import 'dart:convert';

import 'package:flutter/services.dart';

import '../domain/shell_engine.dart';

class VirtualShellEngine implements ShellEngine {
  static const channel = MethodChannel('suar/terminal');
  String get method => 'run';
  @override
  Future<void> stop() => channel.invokeMethod<void>('stop');
  @override
  Future<ShellResult> run(
    Workspace workspace,
    String command, {
    Json? operation,
  }) async {
    if (command.length > 8192) {
      return const ShellResult('', 'Batas input 8192 karakter.', 2);
    }
    try {
      final input = jsonEncode({
        'command': command,
        if (method == 'run') ...{
          'state': workspace.state,
          'history': workspace.history,
        },
        ...?operation,
      });
      final raw = await channel.invokeMethod<String>(method, input);
      final j = jsonDecode(raw!);
      final Json? next = j['state'];
      if (next != null) Workspace(next).validate();
      final String out = j['stdout'], err = j['stderr'];
      if (out.length + err.length > 32768) throw const FormatException();
      return ShellResult(
        out,
        err,
        j['exitCode'],
        next: next,
        edit: j['edit'],
        clear: j['clear'] == true,
      );
    } on PlatformException catch (e) {
      return switch (e.code) {
        'cancelled' => const ShellResult('', 'Dibatalkan.', 130),
        'timeout' => const ShellResult('', 'Waktu habis.', 124),
        _ => ShellResult('', 'Runtime dihentikan (${e.code}). Coba lagi.', 125),
      };
    } catch (_) {
      return const ShellResult(
        '',
        'Respons tidak valid atau batas terlampaui.',
        125,
      );
    }
  }
}

class LinuxVmEngine extends VirtualShellEngine {
  @override
  String get method => 'vm';
}
