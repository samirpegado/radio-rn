import 'package:flutter_test/flutter_test.dart';
import 'package:radio_rn/data/catalog_api.dart';
import 'package:radio_rn/data/catalog_cache.dart';
import 'package:radio_rn/data/catalog_repository.dart';
import 'package:radio_rn/data/models/station.dart';
import 'package:shared_preferences/shared_preferences.dart';

class _FakeApi implements CatalogApi {
  _FakeApi({
    required this.revision,
    required this.stations,
    this.fail = false,
  });

  int revision;
  List<Station> stations;
  bool fail;
  int revisionCalls = 0;
  int stationCalls = 0;

  @override
  Future<int> fetchRevision() async {
    revisionCalls += 1;
    if (fail) throw Exception('offline');
    return revision;
  }

  @override
  Future<List<Station>> fetchStations() async {
    stationCalls += 1;
    if (fail) throw Exception('offline');
    return stations;
  }
}

const _station = Station(
  id: '11111111-1111-1111-1111-111111111111',
  slug: 'marinha-fm-natal',
  name: 'Rádio Marinha',
  city: 'Natal',
  frequency: '100.1 FM',
  streamUrl: 'https://example.com/stream',
);

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  setUp(() {
    SharedPreferences.setMockInitialValues({});
  });

  test('revisão igual não baixa a lista de novo', () async {
    final api = _FakeApi(revision: 5, stations: [_station]);
    final repository = CatalogRepository(api: api, cache: CatalogCache());

    await repository.sync();
    expect(api.stationCalls, 1);

    await repository.sync();
    expect(api.revisionCalls, 2);
    expect(api.stationCalls, 1);
    expect(repository.stations.single.name, 'Rádio Marinha');
  });

  test('revisão diferente atualiza o cache', () async {
    final api = _FakeApi(revision: 1, stations: [_station]);
    final repository = CatalogRepository(api: api, cache: CatalogCache());
    await repository.sync();

    api.revision = 2;
    api.stations = [
      _station,
      const Station(
        id: '22222222-2222-2222-2222-222222222222',
        slug: '98-fm-natal',
        name: '98 FM Natal',
        city: 'Natal',
        streamUrl: 'https://example.com/98',
      ),
    ];
    await repository.sync();

    expect(api.stationCalls, 2);
    expect(repository.stations, hasLength(2));
    expect(repository.revision, 2);
  });

  test('rede fora mantém o cache', () async {
    final api = _FakeApi(revision: 3, stations: [_station]);
    final repository = CatalogRepository(api: api, cache: CatalogCache());
    await repository.sync();

    api.fail = true;
    await repository.sync();

    expect(repository.stations.single.name, 'Rádio Marinha');
    expect(repository.error, isNull);
  });

  test('primeira instalação sem rede deixa a lista vazia', () async {
    final api = _FakeApi(revision: 1, stations: [_station], fail: true);
    final repository = CatalogRepository(api: api, cache: CatalogCache());

    await repository.sync();

    expect(repository.stations, isEmpty);
    expect(repository.error, isNotNull);
  });
}
