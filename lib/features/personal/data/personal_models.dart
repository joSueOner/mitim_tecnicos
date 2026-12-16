class PersonalProfile {
  const PersonalProfile({
    required this.idUsuario,
    required this.nombreUsuario,
    required this.correoUsuario,
    required this.numeroTelefonico,
    required this.numeroDocumento,
    required this.uidFirebase,
    required this.tokenFcm,
    required this.imagePerfil,
    required this.imageCedulaFront,
    required this.imageCedulaBack,
    this.fechaNacimiento,
    this.sexo = '',
    this.estado = false,
  });

  final int idUsuario;
  final String nombreUsuario;
  final String correoUsuario;
  final String numeroTelefonico;
  final String numeroDocumento;
  final String uidFirebase;
  final String tokenFcm;
  final String imagePerfil;
  final String imageCedulaFront;
  final String imageCedulaBack;
  final DateTime? fechaNacimiento;
  final String sexo;
  /// En V2 habilita datos bancarios (cita/estado MITIM).
  final bool estado;

  factory PersonalProfile.fromJson(Map<String, dynamic> json) {
    String firstUrl(dynamic list) {
      if (list is! List || list.isEmpty) return '';
      final first = list.first;
      if (first is Map && first['url'] != null) {
        return first['url'].toString();
      }
      return '';
    }

    List<String> docUrls(dynamic list) {
      if (list is! List) return const [];
      return list
          .whereType<Map>()
          .map((e) => e['url']?.toString() ?? '')
          .where((u) => u.isNotEmpty)
          .toList();
    }

    DateTime? parseBirth(dynamic raw) {
      if (raw == null) return null;
      final text = raw.toString().trim();
      if (text.isEmpty) return null;
      return DateTime.tryParse(text);
    }

    final docs = docUrls(json['foto_documento']);
    return PersonalProfile(
      idUsuario: (json['id_usuario'] as num?)?.toInt() ?? 0,
      nombreUsuario: json['nombre_usuario']?.toString() ?? '',
      correoUsuario: json['correo_usuario']?.toString() ?? '',
      numeroTelefonico: json['numero_telefonico']?.toString() ?? '',
      numeroDocumento: json['numero_documento']?.toString() ?? '',
      uidFirebase: json['uid_firebase']?.toString() ?? '',
      tokenFcm: json['token_fcm']?.toString() ?? '',
      imagePerfil: firstUrl(json['foto_facial']),
      imageCedulaFront: docs.isNotEmpty ? docs[0] : '',
      imageCedulaBack: docs.length > 1 ? docs[1] : '',
      fechaNacimiento: parseBirth(json['fecha_nacimiento']),
      sexo: json['sexo']?.toString() ?? '',
      estado: json['estado'] == true ||
          json['estado'] == 1 ||
          json['estado']?.toString() == 'true',
    );
  }
}

class PersonalUpdateRequest {
  const PersonalUpdateRequest({
    required this.nombreUsuario,
    required this.phoneNumber,
    required this.correoUsuario,
    required this.numeroDocumento,
    this.fotoDocumento,
    this.fotoFacial,
    this.sexo,
    this.fechaNacimiento,
  });

  final String nombreUsuario;
  final String phoneNumber;
  final String correoUsuario;
  final String numeroDocumento;
  final List<String>? fotoDocumento;
  final List<String>? fotoFacial;
  final String? sexo;
  final DateTime? fechaNacimiento;

  Map<String, dynamic> toJson() {
    final phone = phoneNumber.replaceAll(RegExp(r'[\s-]'), '');
    return {
      'nombre_usuario': nombreUsuario,
      'numero_telefonico': phone,
      'correo_usuario': correoUsuario,
      'numero_documento': numeroDocumento,
      'foto_documento': fotoDocumento,
      'foto_facial': fotoFacial,
      'id_tipo_documento': 2,
      'sexo': sexo,
      'fecha_nacimiento': fechaNacimiento?.toIso8601String(),
    };
  }
}
