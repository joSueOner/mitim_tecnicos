class AuthUserData {
  const AuthUserData({
    required this.idUsuario,
    required this.nombreUsuario,
    this.correoUsuario = '',
    this.numeroTelefonico = '',
    this.uidFirebase = '',
    this.tokenFcm = '',
  });

  final int idUsuario;
  final String nombreUsuario;
  final String correoUsuario;
  final String numeroTelefonico;
  final String uidFirebase;
  final String tokenFcm;

  factory AuthUserData.fromJson(Map<String, dynamic> json) {
    return AuthUserData(
      idUsuario: _asInt(json['id_usuario']),
      nombreUsuario: (json['nombre_usuario'] ?? '').toString(),
      correoUsuario: (json['correo_usuario'] ?? '').toString(),
      numeroTelefonico: (json['numero_telefonico'] ?? '').toString(),
      uidFirebase: (json['uid_firebase'] ?? '').toString(),
      tokenFcm: (json['token_fcm'] ?? '').toString(),
    );
  }
}

class AuthSessionResult {
  const AuthSessionResult({
    required this.token,
    required this.user,
  });

  final String token;
  final AuthUserData user;

  factory AuthSessionResult.fromJson(Map<String, dynamic> json) {
    final data = json['data'];
    if (data is! Map<String, dynamic>) {
      throw const FormatException('Respuesta de auth sin data');
    }
    return AuthSessionResult(
      token: (json['token'] ?? '').toString(),
      user: AuthUserData.fromJson(data),
    );
  }
}

class CreateUserRequest {
  const CreateUserRequest({
    this.uidFirebase = '',
    required this.nombreUsuario,
    this.correoUsuario = '',
    this.numeroTelefonico = '',
    this.terminos = true,
    this.latitude = '',
    this.longitude = '',
    this.imageBase64,
    this.habilidades = const [],
  });

  final String uidFirebase;
  final String nombreUsuario;
  final String correoUsuario;
  final String numeroTelefonico;
  final bool terminos;
  final String latitude;
  final String longitude;
  final String? imageBase64;
  final List<int> habilidades;

  Map<String, dynamic> toJson({bool terminosAsString = false}) {
    final map = <String, dynamic>{
      'uid_firebase': uidFirebase,
      'nombre_usuario': nombreUsuario,
      'correo_usuario': correoUsuario,
      'numero_telefonico': numeroTelefonico,
      'terminos': terminosAsString ? terminos.toString() : terminos,
      'latitude': latitude,
      'longitude': longitude,
      'habilidades': habilidades
          .map((id) => {'id_tipo_categoria_servicio': id})
          .toList(),
    };
    if (imageBase64 != null) {
      map['foto_facial'] = [imageBase64];
    }
    return map;
  }
}

int _asInt(dynamic value) {
  if (value is int) return value;
  if (value is String) return int.tryParse(value) ?? 0;
  return 0;
}
