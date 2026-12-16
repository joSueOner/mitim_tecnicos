import 'dart:convert';
import 'dart:developer';

import '../../../core/network/api_client.dart';
import 'skills_models.dart';

class SkillsApi {
  SkillsApi({ApiClient? client}) : _client = client ?? ApiClient();

  final ApiClient _client;

  Future<List<SkillCategory>> getAllSkills() async {
    final response = await _client.get('habilidad/get-habilidad');
    if (response.statusCode != 200 && response.statusCode != 201) {
      log('getAllSkills failed: ${response.statusCode} ${response.body}');
      return [];
    }
    final decoded = jsonDecode(response.body);
    if (decoded is! List) return [];
    return decoded
        .whereType<Map<String, dynamic>>()
        .map(SkillCategory.fromJson)
        .toList();
  }

  Future<List<int>> getUserSkills(String token) async {
    final response = await _client.get(
      'habilidad/get-habilidad-user',
      token: token,
    );
    if (response.statusCode != 200 && response.statusCode != 201) {
      log('getUserSkills failed: ${response.statusCode} ${response.body}');
      return [];
    }
    final decoded = jsonDecode(response.body);
    if (decoded is! List) return [];
    final ids = <int>[];
    for (final item in decoded) {
      if (item is Map<String, dynamic>) {
        final raw = item['id_tipo_categoria_servicio'];
        if (raw is int) {
          ids.add(raw);
        } else if (raw is String) {
          final parsed = int.tryParse(raw);
          if (parsed != null) ids.add(parsed);
        }
      }
    }
    return ids;
  }

  Future<bool> createUserSkills(String token, List<int> skillIds) async {
    final response = await _client.post(
      'habilidad/create-habilidad',
      token: token,
      body: {'id_tipo_categoria_servicios': skillIds},
    );
    if (response.statusCode == 200 || response.statusCode == 201) {
      return true;
    }
    if (response.statusCode == 400 || response.statusCode == 401) {
      final decoded = jsonDecode(response.body);
      final message = decoded is Map ? decoded['message'] : null;
      throw ArgumentError(message?.toString() ?? 'Error al guardar habilidades');
    }
    return false;
  }

  Future<bool> sendSkillsToReview(
    String token,
    List<Map<String, String>> changes,
  ) async {
    final response = await _client.post(
      'users/habilidad-temp',
      token: token,
      body: changes,
    );
    if (response.statusCode == 200 || response.statusCode == 201) {
      return true;
    }
    if (response.statusCode == 400 || response.statusCode == 401) {
      final decoded = jsonDecode(response.body);
      final message = decoded is Map ? decoded['message'] : null;
      throw ArgumentError(
        message?.toString() ?? 'Error al actualizar habilidades',
      );
    }
    return false;
  }
}
