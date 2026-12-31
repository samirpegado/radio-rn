import 'package:audio_service/audio_service.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:radio_rn/audio/car_browse_tree.dart';
import 'package:radio_rn/data/models/station.dart';

const _marinha = Station(
  id: '11111111-1111-1111-1111-111111111111',
  slug: 'marinha-fm-natal',
  name: 'Rádio Marinha',
  city: 'Natal',
  frequency: '100.1 FM',
  streamUrl: 'https://example.com/marinha',
);

const _mossoro = Station(
  id: '22222222-2222-2222-2222-222222222222',
  slug: 'rural-mossoro',
  name: 'Rural Mossoró',
  city: 'Mossoró',
  streamUrl: 'https://example.com/rural',
  logoUrl: 'https://example.com/rural.png',
);

void main() {
  final tree = CarBrowseTree();
  const stations = [_marinha, _mossoro];

  test('raiz mostra Favoritos, Cidades e Todas', () {
    final items = tree.children(
      parentMediaId: AudioService.browsableRootId,
      stations: stations,
      favoriteIds: {_marinha.id},
    );

    expect(items.map((item) => item.title), ['Favoritos', 'Cidades', 'Todas']);
    expect(items.every((item) => item.playable == false), isTrue);
  });

  test('favoritos lista só as rádios marcadas', () {
    final items = tree.children(
      parentMediaId: CarBrowseTree.favoritesId,
      stations: stations,
      favoriteIds: {_marinha.id},
    );

    expect(items, hasLength(1));
    expect(items.single.id, _marinha.id);
    expect(items.single.playable, isTrue);
    expect(items.single.isLive, isTrue);
  });

  test('cidades abre a pasta da cidade escolhida', () {
    final cities = tree.children(
      parentMediaId: CarBrowseTree.citiesId,
      stations: stations,
      favoriteIds: const {},
    );
    expect(cities.map((item) => item.title), ['Mossoró', 'Natal']);

    final natal = tree.children(
      parentMediaId: CarBrowseTree.cityId('Natal'),
      stations: stations,
      favoriteIds: const {},
    );
    expect(natal.single.title, 'Rádio Marinha');
  });

  test('usa o ícone do app quando a rádio não tem logo', () {
    final item = tree.stationItem(_marinha);
    expect(item.artUri.toString(), CarBrowseTree.fallbackArtUri);
    expect(tree.stationItem(_mossoro).artUri.toString(), _mossoro.logoUrl);
  });
}
