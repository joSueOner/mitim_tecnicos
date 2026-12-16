import 'dart:convert';
import 'dart:developer';

import '../../../core/config/server_config.dart';
import '../../../core/network/api_client.dart';
import 'admin_user.dart';
import 'auth_models.dart';

class AuthApi {
  AuthApi({ApiClient? client}) : _client = client ?? ApiClient();

  final ApiClient _client;

  Future<String> sendOtp(String phoneNumber) async {
    final response = await _client.post(
      'twilio/send-otp',
      body: {'phone_number': phoneNumber},
    );
    if (response.statusCode != 200 && response.statusCode != 201) {
      log('sendOtp failed: ${response.statusCode} ${response.body}');
      return '';
    }
    final decoded = jsonDecode(response.body) as Map<String, dynamic>;
    final data = decoded['data'];
    if (data is Map && data['code'] != null) {
      return data['code'].toString();
    }
    return '';
  }

  Future<bool> phoneUserExists(String phoneNumber) async {
    final response = await _client.post(
      'user/login-phone',
      body: {
        'phone_number': phoneNumber,
        'id_tipo_usuario': kTipoUsuarioTecnico,
        'uid_firebase': '',
      },
    );
    if (response.statusCode != 200 && response.statusCode != 201) {
      return false;
    }
    final decoded = jsonDecode(response.body) as Map<String, dynamic>;
    final data = decoded['data'];
    if (data is Map && data['vigencia'] is bool) {
      return data['vigencia'] as bool;
    }
    return false;
  }

  Future<AuthSessionResult?> loginWithPhone(String phoneNumber) async {
    final response = await _client.post(
      'user/login-phone',
      body: {
        'phone_number': phoneNumber,
        'id_tipo_usuario': kTipoUsuarioTecnico,
        'uid_firebase': '',
      },
    );
    if (response.statusCode != 200 && response.statusCode != 201) {
      log('loginWithPhone failed: ${response.statusCode} ${response.body}');
      return null;
    }
    final decoded = jsonDecode(response.body) as Map<String, dynamic>;
    if (decoded['token'] == null || decoded['data'] == null) return null;
    return AuthSessionResult.fromJson(decoded);
  }

  Future<AuthSessionResult?> loginWithFirebaseUid(String uidFirebase) async {
    final response = await _client.post(
      'user/login-uid-firebase',
      body: {
        'uid_firebase': uidFirebase,
        'id_tipo_usuario': '$kTipoUsuarioTecnico',
      },
    );
    if (response.statusCode != 200 && response.statusCode != 201) {
      log('loginWithFirebaseUid failed: ${response.statusCode} ${response.body}');
      return null;
    }
    final decoded = jsonDecode(response.body) as Map<String, dynamic>;
    if (decoded['data'] == null) return null;
    return AuthSessionResult.fromJson(decoded);
  }

  Future<AuthSessionResult?> createUser(
    CreateUserRequest request, {
    bool terminosAsString = false,
  }) async {
    final response = await _client.post(
      'users/create-user',
      body: request.toJson(terminosAsString: terminosAsString),
    );
    if (response.statusCode != 200 && response.statusCode != 201) {
      log('createUser failed: ${response.statusCode} ${response.body}');
      // Respuesta vacía típica cuando el correo ya existe.
      if (response.body.contains('ya está en uso') ||
          response.body.contains('ya esta en uso')) {
        return const AuthSessionResult(
          token: '',
          user: AuthUserData(idUsuario: 0, nombreUsuario: ''),
        );
      }
      return null;
    }
    final decoded = jsonDecode(response.body) as Map<String, dynamic>;
    if (decoded['data'] == null) return null;
    return AuthSessionResult.fromJson(decoded);
  }

  Future<void> updateFirebaseUid({
    required String email,
    required String uidFirebase,
  }) async {
    await _client.put(
      'users/uid-firebase',
      body: {
        'email': email,
        'id_tipo_usuario': kTipoUsuarioTecnico,
        'uid_firebase': uidFirebase,
      },
    );
  }

  Future<bool> saveFcmToken({
    required String jwt,
    required String fcmToken,
  }) async {
    final response = await _client.post(
      'notification/save-token',
      token: jwt,
      body: {'token': fcmToken},
    );
    return response.statusCode == 200 || response.statusCode == 201;
  }

  Future<Map<String, dynamic>?> getProfile(int idUser) async {
    final response = await _client.get('user/get-perfil/$idUser');
    if (response.statusCode != 200 && response.statusCode != 201) {
      return null;
    }
    return jsonDecode(response.body) as Map<String, dynamic>;
  }

  Future<bool> logout({
    required String jwt,
    required int idUser,
  }) async {
    final response = await _client.put(
      'users/logout',
      token: jwt,
      body: {'id_user': idUser, 'token_fcm': null},
    );
    return response.statusCode == 200 || response.statusCode == 201;
  }

  /// Baja lógica de cuenta (mismo endpoint que Proveedores V2).
  Future<bool> deleteAccount({
    required String jwt,
    required String motivo,
  }) async {
    final response = await _client.patch(
      'user-statusapp',
      token: jwt,
      body: {'estado': false, 'motivo': motivo},
    );
    return response.statusCode == 200 || response.statusCode == 201;
  }

  /// Búsqueda de técnicos/proveedores para el panel admin.
  Future<List<AdminUser>> searchProviders(String keyword) async {
    final encoded = Uri.encodeComponent(keyword);
    final response =
        await _client.get('user/like-phone-or-name-provider/$encoded');
    if (response.statusCode != 200 && response.statusCode != 201) {
      return [];
    }
    final decoded = jsonDecode(response.body);
    if (decoded is! Map<String, dynamic>) return [];
    final data = decoded['data'];
    if (data is! List) return [];
    return data
        .whereType<Map<String, dynamic>>()
        .map(AdminUser.fromJson)
        .toList();
  }
}
