import 'dart:convert';
import 'dart:developer';

import '../../../core/network/api_client.dart';
import 'workplace_models.dart';

class WorkplaceApi {
  WorkplaceApi({ApiClient? client}) : _client = client ?? ApiClient();

  final ApiClient _client;

  Future<List<GeoArea>> getProvincias() => _getAreas('distribucion-geografica?search=');

  Future<List<GeoArea>> getDistritos(int provinciaId) =>
      _getAreas('distribucion-geografica?search=$provinciaId');

  Future<List<GeoArea>> getCorregimientos(int distritoId) =>
      _getAreas('distribucion-geografica?search=$distritoId');

  Future<List<GeoArea>> _getAreas(String path) async {
    final response = await _client.get(path);
    if (response.statusCode != 200 && response.statusCode != 201) {
      log('getAreas failed: ${response.statusCode} ${response.body}');
      return [];
    }
    final decoded = jsonDecode(response.body);
    if (decoded is! List) return [];
    return decoded
        .whereType<Map<String, dynamic>>()
        .map(GeoArea.fromJson)
        .toList();
  }

  Future<WorkZoneInfo?> getWorkZone(String token) async {
    final response = await _client.get('trabajo/list', token: token);
    if (response.statusCode != 200 && response.statusCode != 201) {
      log('getWorkZone failed: ${response.statusCode} ${response.body}');
      return null;
    }
    final decoded = jsonDecode(response.body);
    if (decoded is! Map<String, dynamic>) return null;
    return WorkZoneInfo.fromJson(decoded);
  }

  Future<bool> createWorkZone({
    required String token,
    required List<GeoArea> corregimientos,
  }) async {
    final response = await _client.post(
      'trabajo/zona-trabajo',
      token: token,
      body: {
        'coregimientos': corregimientos.map((e) => e.toJson()).toList(),
      },
    );
    if (response.statusCode != 200 && response.statusCode != 201) {
      log('createWorkZone failed: ${response.statusCode} ${response.body}');
      return false;
    }
    return true;
  }

  Future<bool> updateWorkZone({
    required String token,
    required List<GeoArea> corregimientos,
  }) async {
    final response = await _client.post(
      'trabajo/update/zona-trabajo',
      token: token,
      body: {
        'coregimientos': corregimientos.map((e) => e.toJson()).toList(),
      },
    );
    if (response.statusCode != 200 && response.statusCode != 201) {
      log('updateWorkZone failed: ${response.statusCode} ${response.body}');
      return false;
    }
    return true;
  }
}
