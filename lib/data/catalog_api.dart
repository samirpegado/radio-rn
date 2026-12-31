import 'models/station.dart';

abstract class CatalogApi {
  Future<int> fetchRevision();
  Future<List<Station>> fetchStations();
}
