import 'dart:convert';
import 'dart:developer';

import '../../../core/network/api_client.dart';
import 'bank_models.dart';

class BankApi {
  BankApi({ApiClient? client}) : _client = client ?? ApiClient();

  final ApiClient _client;

  Future<BankInfo?> getInfo(String token) async {
    final response = await _client.get('bancos/list', token: token);
    if (response.statusCode != 200 && response.statusCode != 201) {
      log('getBankInfo failed: ${response.statusCode} ${response.body}');
      return null;
    }
    final decoded = jsonDecode(response.body);
    if (decoded == null) return null;
    if (decoded is Map<String, dynamic>) {
      return BankInfo.fromJson(decoded);
    }
    return null;
  }

  Future<BankInfo?> create(String token, BankUpsertRequest request) async {
    final response = await _client.post(
      'bancos/create',
      token: token,
      body: request.toJson(),
    );
    if (response.statusCode != 200 && response.statusCode != 201) {
      log('createBank failed: ${response.statusCode} ${response.body}');
      return null;
    }
    final decoded = jsonDecode(response.body);
    if (decoded is Map<String, dynamic>) {
      return BankInfo.fromJson(decoded);
    }
    return null;
  }

  Future<bool> update(String token, BankUpsertRequest request) async {
    final response = await _client.post(
      'bancos/update',
      token: token,
      body: request.toJson(),
    );
    if (response.statusCode != 200 && response.statusCode != 201) {
      log('updateBank failed: ${response.statusCode} ${response.body}');
      return false;
    }
    return true;
  }
}
