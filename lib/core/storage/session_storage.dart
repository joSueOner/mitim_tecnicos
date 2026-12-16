import 'package:shared_preferences/shared_preferences.dart';

/// Persistencia de sesión local (SharedPreferences).
class SessionStorage {
  SessionStorage._();
  static final SessionStorage instance = SessionStorage._();

  static const _logged = 'logged';
  static const _token = 'token';
  static const _idUser = 'idUser';
  static const _name = 'user_name';
  static const _email = 'user_email';
  static const _phone = 'user_phone';
  static const _uidFirebase = 'user_tokenFiba';
  static const _tokenFcm = 'user_tokenFCM';
  static const _imageUrl = 'user_image_url';
  static const _cedula = 'user_cedula';
  static const _cedulaFront = 'user_cedula_front';
  static const _cedulaBack = 'user_cedula_back';
  static const _fechaNacimiento = 'user_fecha_nacimiento';
  static const _sexo = 'user_sexo';
  static const _idBusiness = 'idBusiness';
  static const _idBank = 'idBank';

  SharedPreferences? _prefs;

  Future<void> init() async {
    _prefs ??= await SharedPreferences.getInstance();
  }

  SharedPreferences get _p {
    final prefs = _prefs;
    if (prefs == null) {
      throw StateError('SessionStorage.init() debe llamarse antes de usarlo.');
    }
    return prefs;
  }

  bool get isLoggedIn => _prefs?.getBool(_logged) ?? false;

  String get token => _prefs?.getString(_token) ?? '';

  int get idUser => _prefs?.getInt(_idUser) ?? 0;

  String get name => _prefs?.getString(_name) ?? '';

  String get email => _prefs?.getString(_email) ?? '';

  String get phone => _prefs?.getString(_phone) ?? '';

  String get uidFirebase => _prefs?.getString(_uidFirebase) ?? '';

  String get tokenFcm => _prefs?.getString(_tokenFcm) ?? '';

  String get imageUrl => _prefs?.getString(_imageUrl) ?? '';

  String get cedula => _prefs?.getString(_cedula) ?? '';

  String get cedulaFront => _prefs?.getString(_cedulaFront) ?? '';

  String get cedulaBack => _prefs?.getString(_cedulaBack) ?? '';

  String get fechaNacimiento => _prefs?.getString(_fechaNacimiento) ?? '';

  String get sexo => _prefs?.getString(_sexo) ?? '';

  int get idBusiness => _prefs?.getInt(_idBusiness) ?? 0;

  int get idBank => _prefs?.getInt(_idBank) ?? 0;

  /// Primer nombre para el saludo del header (ej. "Hola José").
  String get firstName {
    final full = name.trim();
    if (full.isEmpty) return '';
    return full.split(RegExp(r'\s+')).first;
  }

  Future<void> saveSession({
    required String token,
    required int idUser,
    required String name,
    String email = '',
    String phone = '',
    String uidFirebase = '',
    String tokenFcm = '',
    String imageUrl = '',
  }) async {
    await init();
    await _p.setBool(_logged, true);
    await _p.setString(_token, token);
    await _p.setInt(_idUser, idUser);
    await _p.setString(_name, name);
    await _p.setString(_email, email);
    await _p.setString(_phone, phone);
    await _p.setString(_uidFirebase, uidFirebase);
    await _p.setString(_tokenFcm, tokenFcm);
    await _p.setString(_imageUrl, imageUrl);
  }

  Future<void> setTokenFcm(String value) async {
    await init();
    await _p.setString(_tokenFcm, value);
  }

  Future<void> setUidFirebase(String value) async {
    await init();
    await _p.setString(_uidFirebase, value);
  }

  Future<void> setIdBusiness(int value) async {
    await init();
    await _p.setInt(_idBusiness, value);
  }

  Future<void> setIdBank(int value) async {
    await init();
    await _p.setInt(_idBank, value);
  }

  Future<void> setProfilePreview({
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
    await init();
    if (name != null) await _p.setString(_name, name);
    if (email != null) await _p.setString(_email, email);
    if (phone != null) await _p.setString(_phone, phone);
    if (imageUrl != null) await _p.setString(_imageUrl, imageUrl);
    if (uidFirebase != null) await _p.setString(_uidFirebase, uidFirebase);
    if (cedula != null) await _p.setString(_cedula, cedula);
    if (cedulaFront != null) await _p.setString(_cedulaFront, cedulaFront);
    if (cedulaBack != null) await _p.setString(_cedulaBack, cedulaBack);
    if (fechaNacimiento != null) {
      await _p.setString(_fechaNacimiento, fechaNacimiento);
    }
    if (sexo != null) await _p.setString(_sexo, sexo);
  }

  Future<void> clear() async {
    await init();
    await _p.remove(_logged);
    await _p.remove(_token);
    await _p.remove(_idUser);
    await _p.remove(_name);
    await _p.remove(_email);
    await _p.remove(_phone);
    await _p.remove(_uidFirebase);
    await _p.remove(_tokenFcm);
    await _p.remove(_imageUrl);
    await _p.remove(_cedula);
    await _p.remove(_cedulaFront);
    await _p.remove(_cedulaBack);
    await _p.remove(_fechaNacimiento);
    await _p.remove(_sexo);
    await _p.remove(_idBusiness);
    await _p.remove(_idBank);
  }
}
