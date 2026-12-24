import 'dart:convert';

import 'package:material_ui/material_ui.dart';

import '../../../core/theme/app_theme.dart';
import '../../../core/widgets/quest_button.dart';
import '../application/terminal_controller.dart';
import '../domain/shell_engine.dart';

Future<bool> confirm(
  BuildContext context,
  String title,
  String details,
  String action,
) async =>
    await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: Text(title),
        scrollable: true,
        content: SelectableText(details),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx, false),
            child: const Text('Batal'),
          ),
          TextButton(
            onPressed: () => Navigator.pop(ctx, true),
            child: Text(action),
          ),
        ],
      ),
    ) ??
    false;

class FileEditor extends StatefulWidget {
  final TerminalController session;
  final String path;
  final String? template;
  const FileEditor(this.session, this.path, {this.template, super.key});
  @override
  State<FileEditor> createState() => _EditorState();
}

class _EditorState extends State<FileEditor> {
  late final original = widget.session.workspace.read(widget.path);
  late final name = TextEditingController(text: widget.path);
  late final body = TextEditingController(
    text: widget.template ?? original ?? '',
  );
  bool saving = false;
  @override
  void dispose() {
    name.dispose();
    body.dispose();
    super.dispose();
  }

  Future<void> save(bool delete) async {
    if (delete &&
        !await confirm(context, 'Hapus berkas?', widget.path, 'Hapus')) {
      return;
    }
    if (!mounted) return;
    final path = name.text;
    if (!delete &&
        (utf8.encode(body.text).length > 65536 || path.length > 512)) {
      feedbackText(context, 'Batas berkas 64 KiB dan path 512 karakter.');
      return;
    }
    if (!delete &&
        (path.trim().isEmpty || path.endsWith('/') || path.contains('\x00'))) {
      feedbackText(context, 'Isi nama berkas.');
      return;
    }
    setState(() => saving = true);
    final result = await widget.session.execute(
      '',
      operation: {
        'action': delete ? 'delete' : 'save',
        'path': delete
            ? widget.path
            : path.startsWith('~/')
            ? path.replaceFirst('~', home)
            : path,
        'original': original == null ? null : widget.path,
        'body': body.text,
      },
    );
    if (!mounted) return;
    if (result.code == 0) {
      Navigator.pop(context);
    } else {
      setState(() => saving = false);
      feedbackText(context, result.err);
    }
  }

  @override
  Widget build(BuildContext context) => Scaffold(
    appBar: AppBar(
      title: const Text('Editor Suar'),
      actions: [
        if (original != null)
          IconButton(
            tooltip: 'Hapus berkas',
            onPressed: saving ? null : () => save(true),
            icon: const Icon(Icons.delete_outline),
          ),
        TextButton(
          onPressed: saving ? null : () => save(false),
          child: const Text('Simpan'),
        ),
      ],
    ),
    body: SafeArea(
      child: Padding(
        padding: pad,
        child: Column(
          children: [
            TextField(
              controller: name,
              autocorrect: false,
              enableSuggestions: false,
              style: codeStyle,
              decoration: const InputDecoration(
                labelText: 'Path • ubah untuk mengganti nama',
              ),
            ),
            tiny,
            Expanded(
              child: TextField(
                controller: body,
                expands: true,
                maxLines: null,
                keyboardType: TextInputType.multiline,
                autocorrect: false,
                enableSuggestions: false,
                smartQuotesType: SmartQuotesType.disabled,
                smartDashesType: SmartDashesType.disabled,
                textAlignVertical: TextAlignVertical.top,
                style: codeStyle.copyWith(color: paper),
                decoration: const InputDecoration(
                  hintText: 'Isi berkas',
                  isCollapsed: true,
                  border: InputBorder.none,
                ),
              ),
            ),
          ],
        ),
      ),
    ),
  );
}
