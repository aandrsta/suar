import 'package:flutter/services.dart';
import 'package:material_ui/material_ui.dart';

import '../../../core/theme/app_theme.dart';
import '../application/completion.dart';
import '../application/terminal_controller.dart';
import 'editor.dart';

class TerminalInput extends StatefulWidget {
  final TerminalController session;
  final TextEditingController input;
  final FocusNode focus;
  final double size;
  final Future<void> Function(String) run;
  const TerminalInput(
    this.session,
    this.input,
    this.focus,
    this.size,
    this.run, {
    super.key,
  });
  @override
  State<TerminalInput> createState() => _InputState();
}

class _InputState extends State<TerminalInput> {
  TerminalController get session => widget.session;
  TextEditingController get input => widget.input;
  int index = 0;
  String draft = '';
  bool ctrl = false, preview = false;

  void replace(String text, [int? offset]) {
    input.value = TextEditingValue(
      text: text,
      selection: TextSelection.collapsed(offset: offset ?? text.length),
    );
    widget.focus.requestFocus();
  }

  Future<void> submit() async {
    final cmd = input.text;
    if (session.busy || preview || cmd.trim().isEmpty) return;
    if (cmd.contains(RegExp(r'[\r\n]'))) {
      preview = true;
      final ok = await confirm(
        context,
        'Jalankan semua baris?',
        cmd,
        'Jalankan',
      );
      preview = false;
      if (!ok || !mounted) return;
    }
    index = 0;
    replace('');
    await widget.run(cmd);
  }

  void press(String key) {
    if (ctrl) setState(() => ctrl = false);
    if (key == 'CTRL') {
      setState(() => ctrl = true);
      return;
    }
    if (key == 'C') {
      if (session.busy) {
        session.cancel();
      } else {
        replace('');
        session.add('^C', Tone.hint);
      }
      return;
    }
    if (key == 'L') {
      session.clear();
      return;
    }
    if (key == 'ESC') {
      widget.focus.unfocus();
      return;
    }
    if (session.busy) return;
    final history = session.workspace.history;
    final text = input.text, selection = input.selection;
    final start = selection.isValid ? selection.start : text.length,
        end = selection.isValid ? selection.end : text.length;
    if (key == '↑' || key == '↓') {
      if (index == 0) draft = text;
      index = (index + (key == '↑' ? 1 : -1)).clamp(0, history.length);
      replace(index == 0 ? draft : history[history.length - index]);
      return;
    }
    if (key == '←' || key == '→') {
      final offset = key == '←'
          ? start -
                (text.substring(0, start).characters.lastOrNull?.length ?? 0)
          : end + (text.substring(end).characters.firstOrNull?.length ?? 0);
      replace(text, offset);
      return;
    }
    if (key == 'TAB') {
      final head = text.substring(0, start);
      final options = session.linux
          ? [
              'git ',
              'python3 ',
              'pwd ',
              'ls ',
              'uname ',
              'cd ',
              'cat ',
              'help ',
            ].where((s) => s.startsWith(head)).toList()
          : complete(session.workspace, head);
      if (options.length == 1) {
        replace(options.first + text.substring(end), options.first.length);
      } else if (options.isNotEmpty) {
        session.add(options.take(12).join('  '), Tone.hint);
      }
      return;
    }
    replace(text.replaceRange(start, end, key), start + key.length);
  }

  KeyEventResult onKey(FocusNode _, KeyEvent event) {
    if (event is KeyUpEvent) return KeyEventResult.ignored;
    final key = event.logicalKey;
    if (key == LogicalKeyboardKey.enter &&
        !HardwareKeyboard.instance.isShiftPressed) {
      submit();
      return KeyEventResult.handled;
    }
    final action = HardwareKeyboard.instance.isControlPressed
        ? {LogicalKeyboardKey.keyC: 'C', LogicalKeyboardKey.keyL: 'L'}[key]
        : {
            LogicalKeyboardKey.arrowUp: '↑',
            LogicalKeyboardKey.arrowDown: '↓',
            LogicalKeyboardKey.tab: 'TAB',
            LogicalKeyboardKey.escape: 'ESC',
          }[key];
    if (action == null) return KeyEventResult.ignored;
    press(action);
    return KeyEventResult.handled;
  }

  @override
  Widget build(BuildContext context) {
    final compact = MediaQuery.viewInsetsOf(context).bottom > 0;
    return Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        Row(
          children: [
            const Padding(
              padding: EdgeInsets.only(left: 10),
              child: Icon(Icons.chevron_right, color: mint, size: 18),
            ),
            Expanded(
              child: Focus(
                onKeyEvent: onKey,
                child: TextField(
                  key: const ValueKey('command'),
                  controller: input,
                  focusNode: widget.focus,
                  style: codeStyle.copyWith(
                    fontSize: widget.size,
                    color: paper,
                  ),
                  autocorrect: false,
                  enableSuggestions: false,
                  keyboardType: TextInputType.multiline,
                  textInputAction: TextInputAction.send,
                  smartDashesType: SmartDashesType.disabled,
                  smartQuotesType: SmartQuotesType.disabled,
                  maxLines: compact ? 1 : 3,
                  inputFormatters: [
                    TextInputFormatter.withFunction((old, next) {
                      if (next.text.length <= 8192) return next;
                      session.add(
                        'Maksimal 8192 karakter. Input ditolak.',
                        Tone.error,
                      );
                      return old;
                    }),
                  ],
                  onEditingComplete: () {},
                  onSubmitted: (_) => submit(),
                  onChanged: (v) {
                    index = 0;
                    if (ctrl &&
                        v.isNotEmpty &&
                        'cl'.contains(
                          v.substring(v.length - 1).toLowerCase(),
                        )) {
                      replace(v.substring(0, v.length - 1));
                      press(v.substring(v.length - 1).toUpperCase());
                    }
                  },
                  decoration: const InputDecoration(
                    isDense: true,
                    hintText: 'Ketik perintah',
                    border: InputBorder.none,
                  ),
                ),
              ),
            ),
            IconButton(
              tooltip: session.busy ? 'Batalkan perintah' : 'Jalankan',
              icon: Icon(
                session.busy
                    ? Icons.stop_circle_outlined
                    : Icons.keyboard_return,
                color: session.busy ? coral : mint,
              ),
              onPressed: session.busy ? () => press('C') : submit,
            ),
          ],
        ),
        for (final row in [
          ['ESC', 'TAB', 'CTRL', '↑', '↓', '←', '→'],
          ctrl
              ? ['C', 'L', '/', '|', '>', r'$', '&']
              : ['/', '-', '|', '>', r'$', '~', '&'],
        ])
          SizedBox(
            height: compact ? 32 : 41,
            child: Row(
              children: [
                for (final k in row)
                  Expanded(
                    child: Padding(
                      padding: const EdgeInsets.all(1),
                      child: Material(
                        color: ctrl && k == 'CTRL' ? mint : panel,
                        child: InkWell(
                          onTap: () => press(k),
                          child: Center(
                            child: FittedBox(
                              child: Text(
                                k,
                                style: codeStyle.copyWith(
                                  fontSize: k.length > 1 ? 13 : 17,
                                  color: ctrl && k == 'CTRL' ? ink : paper,
                                ),
                              ),
                            ),
                          ),
                        ),
                      ),
                    ),
                  ),
              ],
            ),
          ),
      ],
    );
  }
}
