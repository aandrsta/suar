import 'package:material_ui/material_ui.dart';

import '../theme/app_theme.dart';

class QuestButton extends StatelessWidget {
  final String label;
  final VoidCallback? action;
  final IconData icon;
  const QuestButton(
    this.label,
    this.action, {
    this.icon = Icons.arrow_forward_rounded,
    super.key,
  });
  @override
  Widget build(BuildContext context) => SizedBox(
    width: double.infinity,
    child: FilledButton.icon(
      onPressed: action,
      icon: Icon(icon),
      label: Text(label, textAlign: TextAlign.center),
    ),
  );
}

class Panel extends StatelessWidget {
  final List<Widget> children;
  final Color border;
  const Panel(this.children, {this.border = line, super.key});
  @override
  Widget build(BuildContext context) => Material(
    color: panel,
    shape: RoundedRectangleBorder(
      borderRadius: BorderRadius.circular(12),
      side: BorderSide(color: border),
    ),
    child: Padding(
      padding: pad,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: children,
      ),
    ),
  );
}

class PageBody extends StatelessWidget {
  final List<Widget> children;
  final String title;
  const PageBody(this.title, this.children, {super.key});
  @override
  Widget build(BuildContext context) => Scaffold(
    appBar: AppBar(title: Text(title)),
    body: SafeArea(
      child: SingleChildScrollView(
        padding: pad,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: children,
        ),
      ),
    ),
  );
}

void feedbackText(BuildContext context, String text) {
  ScaffoldMessenger.of(context)
    ..clearSnackBars()
    ..showSnackBar(SnackBar(content: Text(text)));
}
