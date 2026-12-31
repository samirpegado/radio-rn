import 'package:flutter_test/flutter_test.dart';
import 'package:radio_rn/app.dart';
import 'package:radio_rn/audio/radio_player.dart';
import 'package:radio_rn/data/catalog_api.dart';
import 'package:radio_rn/data/catalog_repository.dart';
import 'package:radio_rn/data/models/station.dart';
import 'package:radio_rn/favorites_controller.dart';
import 'package:shared_preferences/shared_preferences.dart';

class _FakeApi implements CatalogApi {
  @override
  Future<int> fetchRevision() async => 1;

  @override
  Future<List<Station>> fetchStations() async => const [
        Station(
          id: '83efa83d-62e8-4c75-a821-150179f193a4',
          slug: 'marinha-fm-natal',
          name: 'Rádio Marinha',
          city: 'Natal',
          frequency: '100.1 FM',
          streamUrl: 'https://example.com/stream',
        ),
      ];
}

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  setUp(() async {
    SharedPreferences.setMockInitialValues({});
    await FavoritesController.instance.load();
  });

  testWidgets('lista a rádio do catálogo', (tester) async {
    final catalog = CatalogRepository(api: _FakeApi());
    await catalog.sync();
    final player = RadioPlayer();

    await tester.pumpWidget(RadioRnApp(catalog: catalog, player: player));
    await tester.pumpAndSettle();

    expect(find.text('Rádio Marinha'), findsOneWidget);
    expect(find.text('Natal · 100.1 FM'), findsOneWidget);
  });
}
