import 'package:material_ui/material_ui.dart';

import '../features/campaign/campaign_controller.dart';
import '../features/quest/quest_screen.dart';
import 'models/quest.dart';
import 'widgets/quest_button.dart';

Future<void> visit(BuildContext context, Widget screen) async {
  await Navigator.of(context)
      .push(MaterialPageRoute<void>(builder: (_) => screen));
}

Future<void> enter(BuildContext context, Campaign g, Chapter c, Quest q) async {
  if (!g.open(q)) {
    feedbackText(
      context,
      'Selesaikan ${g.prerequisite(q)} untuk membuka ${q.title}.',
    );
    return;
  }
  await visit(context, QuestScreen(g, c, q));
}
