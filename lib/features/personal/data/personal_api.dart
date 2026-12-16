import 'dart:convert';
import 'dart:developer';

import '../../../core/network/api_client.dart';
import 'personal_models.dart';

class PersonalApi {
  PersonalApi({ApiClient? client}) : _client = client ?? ApiClient();

  final ApiClient _client;

  Future<PersonalProfile?> getProfile(int idUser) async {
    final response = await _client.get('user/get-perfil/$idUser');
    if (response.statusCode != 200 && response.statusCode != 201) {
      log('getPersonalProfile failed: ${response.statusCode} ${response.body}');
      return null;
    }
    final decoded = jsonDecode(response.body);
    if (decoded is! Map<String, dynamic>) return null;
    final data = decoded['data'];
    if (data is! Map<String, dynamic>) return null;
    return PersonalProfile.fromJson(data);
  }

  Future<bool> updateProfile(
    PersonalUpdateRequest request,
    String token,
  ) async {
    final response = await _client.post(
      'user/update',
      token: token,
      body: request.toJson(),
    );
    if (response.statusCode != 200 && response.statusCode != 201) {
      log('updatePersonalProfile failed: ${response.statusCode} ${response.body}');
      return false;
    }
    return true;
  }

  /// Vincula un UID de Google/Firebase al usuario autenticado.
  Future<bool> createFirebaseUid({
    required String token,
    required String uidFirebase,
  }) async {
    final response = await _client.post(
      'users/create-uid-firebase',
      token: token,
      body: {
        'uid_firebase': uidFirebase,
        'id_tipo_usuario': 2,
      },
    );
    if (response.statusCode != 200 && response.statusCode != 201) {
      log('createFirebaseUid failed: ${response.statusCode} ${response.body}');
      return false;
    }
    final decoded = jsonDecode(response.body);
    if (decoded is Map && decoded['success'] == true) return true;
    return false;
  }
}
