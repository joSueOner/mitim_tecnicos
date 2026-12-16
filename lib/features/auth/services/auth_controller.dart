import 'dart:developer';

import 'package:firebase_messaging/firebase_messaging.dart';
import 'package:flutter/material.dart';

import '../../../core/storage/otp_secure_storage.dart';
import '../../../core/storage/session_storage.dart';
import '../data/auth_api.dart';
import '../data/auth_models.dart';
import 'auth_session.dart';
import 'google_auth_service.dart';

enum AuthOutcome {
  success,
  cancelled,
  needsRegistration,
  failure,
}

class AuthController {
  AuthController({
    AuthApi? api,
    GoogleAuthService? googleAuth,
    OtpSecureStorage? otpStorage,
    AuthSession? session,
  })  : _api = api ?? AuthApi(),
        _googleAuth = googleAuth ?? GoogleAuthService(),
        _otpStorage = otpStorage ?? OtpSecureStorage(),
        _session = session ?? AuthSession.instance;

  final AuthApi _api;
  final GoogleAuthService _googleAuth;
  final OtpSecureStorage _otpStorage;
  final AuthSession _session;

  Future<String?> _resolveFcmToken() async {
    try {
      final token = await FirebaseMessaging.instance.getToken();
      if (token != null && token.isNotEmpty) {
        await SessionStorage.instance.setTokenFcm(token);
      }
      return token;
    } catch (e) {
      log('FCM token unavailable: $e');
      return null;
    }
  }

  Future<void> _persistAndNotify(AuthSessionResult result) async {
    final fcm = await _resolveFcmToken();
    await _session.apply(result, tokenFcm: fcm);
    if (fcm != null && fcm.isNotEmpty && result.token.isNotEmpty) {
      await _api.saveFcmToken(jwt: result.token, fcmToken: fcm);
    }
  }

  /// Login con Google → create-user o login-uid-firebase.
  Future<AuthOutcome> loginWithGoogle() async {
    try {
      final google = await _googleAuth.signIn();
      if (google == null) return AuthOutcome.cancelled;

      final user = google.user;
      await SessionStorage.instance.setUidFirebase(user.uid);
      await SessionStorage.instance.setProfilePreview(
        name: user.displayName ?? '',
        email: user.email ?? '',
        imageUrl: user.photoURL ?? '',
      );

      final create = await _api.createUser(
        CreateUserRequest(
          uidFirebase: user.uid,
          nombreUsuario: user.displayName ?? '',
          correoUsuario: user.email ?? '',
          numeroTelefonico: '',
          terminos: true,
          imageBase64: '',
        ),
      );

      if (create != null &&
          create.token.isNotEmpty &&
          create.user.idUsuario > 0) {
        await _persistAndNotify(create);
        return AuthOutcome.success;
      }

      // Usuario ya existía o create falló → login por UID.
      if (user.email != null && user.email!.isNotEmpty) {
        await _api.updateFirebaseUid(
          email: user.email!,
          uidFirebase: user.uid,
        );
      }

      final login = await _api.loginWithFirebaseUid(user.uid);
      if (login == null || login.token.isEmpty) {
        return AuthOutcome.failure;
      }
      await _persistAndNotify(login);
      return AuthOutcome.success;
    } catch (e, st) {
      log('loginWithGoogle error: $e\n$st');
      return AuthOutcome.failure;
    }
  }

  Future<AuthOutcome> sendPhoneOtp(String phoneNumber) async {
    try {
      final code = await _api.sendOtp(phoneNumber);
      if (code.isEmpty) return AuthOutcome.failure;
      await _otpStorage.saveOtpWithNumber(code, phoneNumber);
      return AuthOutcome.success;
    } catch (e, st) {
      log('sendPhoneOtp error: $e\n$st');
      return AuthOutcome.failure;
    }
  }

  /// Valida OTP desde perfil personal (no hace login; solo confirma el número).
  Future<AuthOutcome> verifyOtpForProfile(
    String phoneNumber,
    String otp,
  ) async {
    try {
      final valid = await _otpStorage.validateOtp(otp);
      if (!valid) return AuthOutcome.failure;
      await SessionStorage.instance.setProfilePreview(phone: phoneNumber);
      await _otpStorage.deleteOtp();
      return AuthOutcome.success;
    } catch (e, st) {
      log('verifyOtpForProfile error: $e\n$st');
      return AuthOutcome.failure;
    }
  }

  /// Valida OTP local y decide si el teléfono ya tiene cuenta.
  Future<AuthOutcome> verifyOtpAndLogin(String phoneNumber, String otp) async {
    try {
      final valid = await _otpStorage.validateOtp(otp);
      if (!valid) return AuthOutcome.failure;

      final exists = await _api.phoneUserExists(phoneNumber);
      if (!exists) return AuthOutcome.needsRegistration;

      final login = await _api.loginWithPhone(phoneNumber);
      if (login == null || login.token.isEmpty) {
        return AuthOutcome.failure;
      }
      await _persistAndNotify(login);
      await _otpStorage.deleteOtp();
      return AuthOutcome.success;
    } catch (e, st) {
      log('verifyOtpAndLogin error: $e\n$st');
      return AuthOutcome.failure;
    }
  }

  Future<AuthOutcome> registerWithPhone({
    required String phoneNumber,
    required String fullName,
  }) async {
    try {
      final uid = SessionStorage.instance.uidFirebase;
      final result = await _api.createUser(
        CreateUserRequest(
          uidFirebase: uid,
          nombreUsuario: fullName.trim(),
          correoUsuario: '',
          numeroTelefonico: phoneNumber,
          terminos: true,
        ),
        terminosAsString: true,
      );
      if (result == null || result.token.isEmpty || result.user.idUsuario <= 0) {
        return AuthOutcome.failure;
      }
      await _persistAndNotify(result);
      await _otpStorage.deleteOtp();
      return AuthOutcome.success;
    } catch (e, st) {
      log('registerWithPhone error: $e\n$st');
      return AuthOutcome.failure;
    }
  }

  /// Impersonación admin: login como técnico por UID Firebase.
  Future<AuthOutcome> loginAsProviderUid(String uidFirebase) async {
    try {
      if (uidFirebase.isEmpty) return AuthOutcome.failure;
      final login = await _api.loginWithFirebaseUid(uidFirebase);
      if (login == null || login.token.isEmpty) {
        return AuthOutcome.failure;
      }
      await _persistAndNotify(login);
      return AuthOutcome.success;
    } catch (e, st) {
      log('loginAsProviderUid error: $e\n$st');
      return AuthOutcome.failure;
    }
  }

  Future<void> logout() async {
    final jwt = _session.token;
    final id = _session.idUser;
    try {
      if (jwt.isNotEmpty && id > 0) {
        await _api.logout(jwt: jwt, idUser: id);
      }
    } catch (e) {
      log('logout API error: $e');
    }
    try {
      await _googleAuth.signOut();
    } catch (e) {
      log('Google signOut error: $e');
    }
    await _session.clear();
  }

  void goToShell(BuildContext context) {
    // AuthGate escucha AuthSession; no hace falta navegar si home es AuthGate.
    // Si estamos en un push stack (OTP), limpiamos la pila.
    Navigator.of(context).popUntil((route) => route.isFirst);
  }
}
