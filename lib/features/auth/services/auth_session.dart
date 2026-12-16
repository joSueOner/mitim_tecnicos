import 'package:flutter/foundation.dart';

import '../../../core/storage/session_storage.dart';
import '../data/auth_models.dart';

/// Sesión observable para AuthGate y el shell.
class AuthSession extends ChangeNotifier {
  AuthSession._();
  static final AuthSession instance = AuthSession._();

  final SessionStorage _storage = SessionStorage.instance;

  bool _ready = false;
  bool get ready => _ready;

  bool get isLoggedIn => _storage.isLoggedIn && _storage.token.isNotEmpty;

  String get fullName => _storage.name;
  String get firstName => _storage.firstName;
  String get token => _storage.token;
  int get idUser => _storage.idUser;
  String get imageUrl => _storage.imageUrl;

  Future<void> load() async {
    await _storage.init();
    _ready = true;
    notifyListeners();
  }

  Future<void> apply(AuthSessionResult result, {String? tokenFcm}) async {
    await _storage.saveSession(
      token: result.token,
      idUser: result.user.idUsuario,
      name: result.user.nombreUsuario,
      email: result.user.correoUsuario,
      phone: result.user.numeroTelefonico,
      uidFirebase: result.user.uidFirebase,
      tokenFcm: tokenFcm ?? result.user.tokenFcm,
    );
    notifyListeners();
  }

  Future<void> clear() async {
    await _storage.clear();
    notifyListeners();
  }

  Future<void> refreshProfilePreview({
    String? name,
    String? email,
    String? phone,
    String? imageUrl,
    String? uidFirebase,
    String? cedula,
    String? cedulaFront,
    String? cedulaBack,
    String? fechaNacimiento,
    String? sexo,
  }) async {
    await _storage.setProfilePreview(
      name: name,
      email: email,
      phone: phone,
      imageUrl: imageUrl,
      uidFirebase: uidFirebase,
      cedula: cedula,
      cedulaFront: cedulaFront,
      cedulaBack: cedulaBack,
      fechaNacimiento: fechaNacimiento,
      sexo: sexo,
    );
    notifyListeners();
  }
}
