import 'package:material_ui/material_ui.dart';

import 'core/brand.dart';
import 'core/theme/app_theme.dart';
import 'core/widgets/quest_button.dart';
import 'features/campaign/campaign_controller.dart';
import 'features/map/map_screen.dart';
import 'features/map/profile.dart';

class MyApp extends StatefulWidget {
  final Future<Campaign> Function() load;
  const MyApp({required this.load, super.key});
  @override
  State<MyApp> createState() => _AppState();
}

class _AppState extends State<MyApp> {
  late Future<Campaign> game = widget.load();
  @override
  Widget build(BuildContext context) => MaterialApp(
    title: appName,
    debugShowCheckedModeBanner: false,
    theme: gameTheme(),
    builder: (context, child) => ColoredBox(
      color: ink,
      child: Center(
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 520),
          child: child,
        ),
      ),
    ),
    home: FutureBuilder(
      future: game,
      builder: (context, snapshot) {
        if (snapshot.hasError) {
          return Scaffold(
            body: SafeArea(
              child: Center(
                child: Padding(
                  padding: pad,
                  child: Panel([
                    const Text(
                      'Peta atau progres gagal dimuat. Data lama tetap disimpan.',
                    ),
                    gap,
                    QuestButton(
                      'Coba lagi',
                      () => setState(() => game = widget.load()),
                    ),
                  ]),
                ),
              ),
            ),
          );
        }
        final g = snapshot.data;
        if (g == null) {
          return const Scaffold(
            body: Center(child: CircularProgressIndicator()),
          );
        }
        return ListenableBuilder(
          listenable: g,
          builder: (_, child) => g.record('profile').isEmpty
              ? Profile(g)
              : AbsorbPointer(
                  absorbing: g.busy,
                  child: MapScreen(g, key: ValueKey(g.path)),
                ),
        );
      },
    ),
  );
}
