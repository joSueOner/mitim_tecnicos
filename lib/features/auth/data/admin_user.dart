class AdminUser {
  const AdminUser({
    required this.idUsuario,
    required this.uidFirebase,
    required this.nombreUsuario,
    this.correoUsuario = '',
    this.numeroTelefonico = '',
  });

  final int idUsuario;
  final String uidFirebase;
  final String nombreUsuario;
  final String correoUsuario;
  final String numeroTelefonico;

  factory AdminUser.fromJson(Map<String, dynamic> json) {
    return AdminUser(
      idUsuario: _asInt(json['id_usuario']),
      uidFirebase: (json['uid_firebase'] ?? '').toString(),
      nombreUsuario: (json['nombre_usuario'] ?? '').toString(),
      correoUsuario: (json['correo_usuario'] ?? '').toString(),
      numeroTelefonico: (json['numero_telefonico'] ?? '').toString(),
    );
  }

  static int _asInt(dynamic value) {
    if (value is int) return value;
    if (value is String) return int.tryParse(value) ?? 0;
    return 0;
  }
}
