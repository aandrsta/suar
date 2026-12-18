import 'package:flutter/services.dart';
import 'package:material_ui/material_ui.dart';

import 'app.dart';
import 'core/database/app_database.dart';
import 'features/campaign/campaign_controller.dart';
import 'features/campaign/campaign_repository.dart';
import 'features/progress/progress_repository.dart';

Future<Campaign> start() async {
  final chapters = await loadCampaign();
  final repo = ProgressRepository(await openGame());
  await repo.read();
  return Campaign(chapters, repo);
}

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await SystemChrome.setPreferredOrientations([DeviceOrientation.portraitUp]);
  runApp(const MyApp(load: start));
}
