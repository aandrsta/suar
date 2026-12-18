import 'package:suar/features/campaign/campaign_controller.dart';
import 'package:suar/features/campaign/campaign_repository.dart';
import 'package:suar/features/progress/progress_repository.dart';
import 'package:suar/core/database/app_database.dart';
import 'package:sqflite_common_ffi/sqflite_ffi.dart';

Future<Campaign> game() async {
  sqfliteFfiInit();
  final store = ProgressRepository(
    await openGame(
      factory: databaseFactoryFfiNoIsolate,
      path: inMemoryDatabasePath,
    ),
  );
  await store.read();
  return Campaign(await loadCampaign(), store);
}

Future<void> waitSave(Campaign g) async {
  for (int i = 0; i < 100 && g.busy; i++) {
    await Future<void>.delayed(const Duration(milliseconds: 10));
  }
}
