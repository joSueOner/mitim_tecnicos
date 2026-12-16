import 'dart:convert';
import 'dart:developer';

import '../../../core/network/api_client.dart';
import 'business_models.dart';

class BusinessApi {
  BusinessApi({ApiClient? client}) : _client = client ?? ApiClient();

  final ApiClient _client;

  Future<BusinessProfile?> getProfile(String token) async {
    final response = await _client.get(
      'negocio/get-perfil-negocio',
      token: token,
    );
    if (response.statusCode != 200 && response.statusCode != 201) {
      log('getBusinessProfile failed: ${response.statusCode} ${response.body}');
      return null;
    }
    final decoded = jsonDecode(response.body);
    if (decoded is! Map<String, dynamic>) return null;
    final data = decoded['data'];
    if (data is! Map<String, dynamic>) return null;
    return BusinessProfile.fromJson(data);
  }

  Future<BusinessUpsertResult?> create(
    BusinessUpsertRequest request,
    String token,
  ) async {
    final response = await _client.post(
      'negocio/create',
      token: token,
      body: request.toJson(),
    );
    if (response.statusCode != 200 && response.statusCode != 201) {
      log('createBusiness failed: ${response.statusCode} ${response.body}');
      return null;
    }
    final decoded = jsonDecode(response.body) as Map<String, dynamic>;
    return BusinessUpsertResult.fromJson(decoded);
  }

  Future<BusinessUpsertResult?> update(
    BusinessUpsertRequest request,
    String token,
  ) async {
    final response = await _client.post(
      'negocio/update',
      token: token,
      body: request.toJson(),
    );
    if (response.statusCode != 200 && response.statusCode != 201) {
      log('updateBusiness failed: ${response.statusCode} ${response.body}');
      return null;
    }
    final decoded = jsonDecode(response.body) as Map<String, dynamic>;
    return BusinessUpsertResult.fromJson(decoded);
  }

  /// GET `negocio/checked` → estado en línea (V2 getStatusProveedor).
  Future<bool?> getOnlineStatus(String token) async {
    final response = await _client.get('negocio/checked', token: token);
    if (response.statusCode != 200 && response.statusCode != 201) {
      log('getOnlineStatus failed: ${response.statusCode} ${response.body}');
      return null;
    }
    try {
      final decoded = jsonDecode(response.body);
      if (decoded is! Map) return null;
      final raw = decoded['en_linea'] ??
          (decoded['data'] is Map ? decoded['data']['en_linea'] : null);
      if (raw == null) return null;
      if (raw is bool) return raw;
      if (raw is num) return raw != 0;
      final text = raw.toString().trim().toLowerCase();
      return text == '1' || text == 'true';
    } catch (e, st) {
      log('getOnlineStatus parse error: $e\n$st');
      return null;
    }
  }

  /// POST `negocio/change-status` con `en_linea` 1|0 (V2 changeStatusProveedor).
  Future<bool> setOnlineStatus(String token, bool online) async {
    final response = await _client.postForm(
      'negocio/change-status',
      token: token,
      body: {'en_linea': online ? '1' : '0'},
    );
    if (response.statusCode != 200 && response.statusCode != 201) {
      log('setOnlineStatus failed: ${response.statusCode} ${response.body}');
      return false;
    }
    return true;
  }
}
