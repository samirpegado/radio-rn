import 'package:audio_service/audio_service.dart';
import 'package:flutter/foundation.dart';
import 'package:material_ui/material_ui.dart';

import 'app.dart';
import 'audio/radio_player.dart';
import 'config.dart';
import 'data/catalog_repository.dart';
import 'data/supabase_catalog_api.dart';
import 'favorites_controller.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await FavoritesController.instance.load();

  final catalog = CatalogRepository(api: SupabaseCatalogApi());
  await catalog.loadCache();

  late final RadioPlayer player;
  if (kIsWeb) {
    player = RadioPlayer();
  } else {
    player = await AudioService.init(
      builder: () => RadioPlayer(catalog: catalog),
      config: const AudioServiceConfig(
        androidNotificationChannelId: 'com.sgapps.radio_rn.audio',
        androidNotificationChannelName: 'Radio RN',
        androidNotificationOngoing: true,
        artDownscaleWidth: 256,
        artDownscaleHeight: 256,
        androidBrowsableRootExtras: {
          AndroidContentStyle.supportedKey: true,
          AndroidContentStyle.browsableHintKey:
              AndroidContentStyle.listItemHintValue,
          AndroidContentStyle.playableHintKey:
              AndroidContentStyle.listItemHintValue,
        },
      ),
    );
  }
  await player.configureSession();

  if (AppConfig.hasSupabase) {
    catalog.sync();
  } else if (catalog.stations.isEmpty) {
    catalog.loading = false;
    catalog.error =
        'Configure a URL e a chave pública do Supabase em environment.dart.';
  }

  runApp(RadioRnApp(catalog: catalog, player: player));
}
