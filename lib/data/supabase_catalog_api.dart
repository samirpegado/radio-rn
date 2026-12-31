import 'dart:convert';

import 'package:http/http.dart' as http;

import '../config.dart';
import 'catalog_api.dart';
import 'models/station.dart';

class SupabaseCatalogApi implements CatalogApi {
  SupabaseCatalogApi({
    http.Client? client,
    String? supabaseUrl,
    String? anonKey,
  })  : _client = client ?? http.Client(),
        _supabaseUrl = supabaseUrl ?? AppConfig.supabaseUrl,
        _anonKey = anonKey ?? AppConfig.supabaseAnonKey;

  final http.Client _client;
  final String _supabaseUrl;
  final String _anonKey;

  Map<String, String> get _headers => {
        'apikey': _anonKey,
        'Authorization': 'Bearer $_anonKey',
        'Accept': 'application/json',
      };

  @override
  Future<int> fetchRevision() async {
    final uri = Uri.parse('$_supabaseUrl/rest/v1/rpc/radio_get_catalog_revision');
    final response = await _client.post(
      uri,
      headers: {
        ..._headers,
        'Content-Type': 'application/json',
      },
      body: '{}',
    );
    if (response.statusCode < 200 || response.statusCode >= 300) {
      throw CatalogApiException(
        'Não foi possível consultar a revisão do catálogo.',
        statusCode: response.statusCode,
      );
    }
    final decoded = jsonDecode(response.body);
    if (decoded is num) return decoded.toInt();
    throw const CatalogApiException('A revisão do catálogo veio em formato inválido.');
  }

  @override
  Future<List<Station>> fetchStations() async {
    final uri = Uri.parse(
      '$_supabaseUrl/rest/v1/radio_stations'
      '?is_active=eq.true&order=sort_order.asc,name.asc',
    );
    final response = await _client.get(uri, headers: _headers);
    if (response.statusCode < 200 || response.statusCode >= 300) {
      throw CatalogApiException(
        'Não foi possível baixar a lista de rádios.',
        statusCode: response.statusCode,
      );
    }
    final decoded = jsonDecode(response.body);
    if (decoded is! List) {
      throw const CatalogApiException('A lista de rádios veio em formato inválido.');
    }
    return decoded
        .whereType<Map>()
        .map((item) => Station.fromJson(Map<String, dynamic>.from(item)))
        .toList();
  }
}

class CatalogApiException implements Exception {
  const CatalogApiException(this.message, {this.statusCode});

  final String message;
  final int? statusCode;

  @override
  String toString() => message;
}
