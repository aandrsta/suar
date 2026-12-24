import 'package:material_ui/material_ui.dart';

import '../../../core/models/quest.dart' show Quest;
import '../../../core/router.dart';
import '../../../core/theme/app_theme.dart';
import '../application/terminal_controller.dart';
import '../quest/labs.dart';
import 'editor.dart';
import 'lab_panel.dart';
import 'terminal_input.dart';

class TerminalScreen extends StatefulWidget {
  final Quest? quest;
  final String mode;
  final TerminalController? controller;
  const TerminalScreen({
    this.quest,
    this.mode = 'playground',
    this.controller,
    super.key,
  });
  @override
  State<TerminalScreen> createState() => _TerminalState();
}

class _TerminalState extends State<TerminalScreen> {
  late final session =
      widget.controller ?? TerminalController(widget.quest?.id ?? widget.mode);
  final input = TextEditingController();
  final focus = FocusNode();
  final scroll = ScrollController();
  double size = 14;
  bool follow = true;
  bool get lab => widget.quest != null || exercises.containsKey(session.id);
  String get title =>
      widget.quest?.alias ??
      exercises[session.id]?.$1 ??
      (session.linux ? 'Linux VM' : 'Playground');

  @override
  void initState() {
    super.initState();
    session.addListener(changed);
    session.load();
  }

  void changed() {
    if (!mounted) return;
    setState(() {});
    if (follow) {
      WidgetsBinding.instance.addPostFrameCallback((_) {
        if (scroll.hasClients && follow) {
          scroll.jumpTo(scroll.position.maxScrollExtent);
        }
      });
    }
  }

  @override
  void dispose() {
    session.removeListener(changed);
    session.dispose();
    scroll.dispose();
    input.dispose();
    focus.dispose();
    super.dispose();
  }

  Future<void> run(String command) async {
    if (command.trim() == 'exit') {
      Navigator.pop(context);
      return;
    }
    final result = await session.execute(command);
    if (mounted && result.edit != null) await openEditor(result.edit!);
  }

  Future<void> openEditor(String path, {String? template}) async {
    focus.unfocus();
    if (template != null && session.workspace.read(path) != null) {
      if (!await confirm(
            context,
            'Buka contoh baru?',
            'Isi $path akan diganti jika kamu menyimpan contoh ini.',
            'Lanjutkan',
          ) ||
          !mounted) {
        return;
      }
    }
    await visit(context, FileEditor(session, path, template: template));
  }

  void panelLab() {
    focus.unfocus();
    showModalBottomSheet<void>(
      context: context,
      isScrollControlled: true,
      useSafeArea: true,
      showDragHandle: true,
      builder: (ctx) => FractionallySizedBox(
        heightFactor: .84,
        child: LabPanel(session, widget.quest, (block, editor) {
          Navigator.pop(ctx);
          if (editor) {
            openEditor(checker, template: block);
          } else {
            input.value = TextEditingValue(
              text: block,
              selection: TextSelection.collapsed(offset: block.length),
            );
            focus.requestFocus();
          }
        }),
      ),
    );
  }

  Future<void> menu(String action) async {
    switch (action) {
      case 'bigger':
      case 'smaller':
        setState(
          () => size = (size + (action == 'bigger' ? 2 : -2)).clamp(10, 22),
        );
      case 'editor':
        await openEditor('');
      case 'help':
        await run('help');
      case 'reset':
        final scope = session.space == 'campaign'
            ? 'Semua file dan riwayat lab kampanye akan dihapus. XP dan jurnal tetap aman.'
            : 'File dan riwayat $title akan dihapus.';
        if (await confirm(context, 'Reset ruang kerja?', scope, 'Reset') &&
            mounted) {
          await session.reset();
          input.clear();
        }
      case 'practice':
        final mode = await showModalBottomSheet<String>(
          context: context,
          showDragHandle: true,
          builder: (ctx) => SafeArea(
            child: ListView(
              shrinkWrap: true,
              children: [
                const Padding(
                  padding: pad,
                  child: Text('Latihan mandiri', style: titleStyle),
                ),
                for (final e in exercises.entries)
                  ListTile(
                    leading: const Icon(Icons.build_outlined, color: mint),
                    title: Text(e.value.$1),
                    subtitle: Text(e.value.$2),
                    onTap: () => Navigator.pop(ctx, e.key),
                  ),
              ],
            ),
          ),
        );
        if (mode != null && mounted) {
          await visit(context, TerminalScreen(mode: mode));
        }
      case 'vm':
        if (await confirm(
              context,
              'Linux VM • eksperimen',
              'Git dan Python berjalan di Linux x86 lokal. Boot memakai RAM ekstra dan bisa memakan hingga 4 menit. File VM hilang saat keluar atau dibatalkan.',
              'Buka VM',
            ) &&
            mounted) {
          await visit(context, const TerminalScreen(mode: 'vm'));
        }
    }
  }

  @override
  Widget build(BuildContext context) {
    final locked = session.busy || !session.ready;
    final items = {
      if (widget.mode == 'playground' && widget.quest == null) ...{
        'practice': 'Latihan mandiri',
        'vm': 'Linux VM • Git & Python',
      },
      if (!session.linux) 'editor': 'Berkas baru',
      'help': 'Bantuan',
      'bigger': 'Perbesar teks',
      'smaller': 'Perkecil teks',
      'reset': 'Reset ruang kerja',
    };
    return Scaffold(
      appBar: AppBar(
        titleSpacing: 0,
        leading: IconButton(
          onPressed: () => Navigator.maybePop(context),
          tooltip: widget.quest == null ? 'Kembali' : 'Kembali ke quest',
          icon: const Icon(Icons.arrow_back),
        ),
        title: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              title,
              style: titleStyle.copyWith(fontSize: 21),
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
            ),
            Text(
              session.linux ? 'VM • OFFLINE' : 'VIRTUAL • OFFLINE',
              style: tagStyle.copyWith(color: mint, fontSize: 10),
              maxLines: 1,
            ),
          ],
        ),
        actions: [
          if (lab)
            IconButton(
              tooltip: 'Objektif dan materi',
              onPressed: locked ? null : panelLab,
              icon: const Icon(Icons.menu_book_outlined),
            ),
          PopupMenuButton<String>(
            enabled: !locked,
            tooltip: 'Menu Suar To Go',
            onSelected: menu,
            itemBuilder: (_) => [
              for (final e in items.entries)
                PopupMenuItem(value: e.key, child: Text(e.value)),
            ],
          ),
        ],
      ),
      body: SafeArea(
        child: !session.ready
            ? Center(
                child: session.failed
                    ? const Text('Gagal memuat ruang kerja. Coba buka ulang.')
                    : const CircularProgressIndicator(),
              )
            : LayoutBuilder(
                builder: (context, box) {
                  final compact = box.maxHeight < 280;
                  return Column(
                    children: [
                      if (lab && box.maxHeight > 180)
                        Container(
                          color: panel,
                          height: compact ? 36 : 48,
                          child: Row(
                            children: [
                              Expanded(
                                child: TextButton(
                                  onPressed: locked ? null : panelLab,
                                  child: Text(
                                    'Objektif  ${session.checks.values.where((v) => v).length}/${session.checks.length}',
                                    maxLines: 1,
                                    overflow: TextOverflow.ellipsis,
                                  ),
                                ),
                              ),
                              TextButton(
                                onPressed: locked ? null : session.check,
                                child: const Text('Cek hasil'),
                              ),
                            ],
                          ),
                        ),
                      Expanded(
                        child: NotificationListener<ScrollNotification>(
                          onNotification: (n) {
                            if (n is ScrollUpdateNotification &&
                                    n.dragDetails != null ||
                                n is ScrollEndNotification) {
                              follow = n.metrics.extentAfter < 24;
                            }
                            return false;
                          },
                          child: SelectionArea(
                            child: SingleChildScrollView(
                              controller: scroll,
                              padding: const EdgeInsets.fromLTRB(12, 8, 12, 4),
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.stretch,
                                children: [
                                  if (session.entries.length == 1 && !compact)
                                    Text(
                                      'Suar To Go',
                                      style: titleStyle.copyWith(color: gold),
                                    ),
                                  for (final (text, tone) in session.entries)
                                    Text(
                                      text,
                                      style: codeStyle.copyWith(
                                        fontSize: size,
                                        color: switch (tone) {
                                          Tone.prompt => mint,
                                          Tone.error => coral,
                                          Tone.hint => muted,
                                          Tone.output => paper,
                                        },
                                      ),
                                    ),
                                ],
                              ),
                            ),
                          ),
                        ),
                      ),
                      if (session.busy)
                        const LinearProgressIndicator(minHeight: 2, color: mint)
                      else if (box.maxHeight > 170)
                        Padding(
                          padding: const EdgeInsets.symmetric(horizontal: 12),
                          child: Align(
                            alignment: Alignment.centerLeft,
                            child: Text(
                              session.prompt,
                              style: codeStyle.copyWith(
                                fontSize: size,
                                height: 1.25,
                              ),
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                            ),
                          ),
                        ),
                      ConstrainedBox(
                        constraints: BoxConstraints(
                          maxHeight: (box.maxHeight - (lab ? 48 : 0) - 48)
                              .clamp(0.0, box.maxHeight),
                        ),
                        child: SingleChildScrollView(
                          reverse: true,
                          child: TerminalInput(
                            session,
                            input,
                            focus,
                            size,
                            run,
                          ),
                        ),
                      ),
                    ],
                  );
                },
              ),
      ),
    );
  }
}
