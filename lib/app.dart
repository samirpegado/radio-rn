import 'package:material_ui/material_ui.dart';

import 'audio/radio_player.dart';
import 'data/catalog_repository.dart';
import 'features/stations/home_screen.dart';
import 'theme/radio_rn_theme.dart';

class RadioRnApp extends StatelessWidget {
  const RadioRnApp({
    super.key,
    required this.catalog,
    required this.player,
  });

  final CatalogRepository catalog;
  final RadioPlayer player;

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Radio RN',
      debugShowCheckedModeBanner: false,
      theme: radioRnTheme(radioRnLight),
      darkTheme: radioRnTheme(radioRnDark),
      home: HomeScreen(catalog: catalog, player: player),
    );
  }
}
