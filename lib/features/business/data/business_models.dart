class BusinessPhoto {
  const BusinessPhoto({this.url = '', this.idArchivo});

  final String url;
  final int? idArchivo;

  factory BusinessPhoto.fromJson(Map<String, dynamic> json) {
    return BusinessPhoto(
      url: (json['url'] ?? '').toString(),
      idArchivo: json['id_archivo'] is int
          ? json['id_archivo'] as int
          : int.tryParse('${json['id_archivo'] ?? ''}'),
    );
  }
}

class BusinessProfile {
  const BusinessProfile({
    this.idNegocio = 0,
    this.nombreNegocio = '',
    this.experiencia = '1',
    this.descripcionExperiencia = '',
    this.fotosTrabajo = const [],
    this.fotosOperacion = const [],
  });

  final int idNegocio;
  final String nombreNegocio;
  final String experiencia;
  final String descripcionExperiencia;
  final List<BusinessPhoto> fotosTrabajo;
  final List<BusinessPhoto> fotosOperacion;

  factory BusinessProfile.fromJson(Map<String, dynamic> json) {
    final fotos = <BusinessPhoto>[];
    final rawFotos = json['fotos_trabajo'];
    if (rawFotos is List) {
      for (final item in rawFotos) {
        if (item is Map<String, dynamic>) {
          fotos.add(BusinessPhoto.fromJson(item));
        }
      }
    }

    final ops = <BusinessPhoto>[];
    final rawOps = json['foto_aviso_op'];
    if (rawOps is List) {
      for (final item in rawOps) {
        if (item is Map<String, dynamic>) {
          ops.add(BusinessPhoto.fromJson(item));
        }
      }
    }

    return BusinessProfile(
      idNegocio: _asInt(json['id_negocio']),
      nombreNegocio: (json['nombre_negocio'] ?? '').toString(),
      experiencia: (json['experiencia'] ?? '1').toString(),
      descripcionExperiencia:
          (json['descripcion_experiencia'] ?? '').toString(),
      fotosTrabajo: fotos,
      fotosOperacion: ops,
    );
  }

  static int _asInt(dynamic value) {
    if (value is int) return value;
    if (value is String) return int.tryParse(value) ?? 0;
    return 0;
  }
}

class BusinessUpsertRequest {
  const BusinessUpsertRequest({
    required this.nombreNegocio,
    required this.experiencia,
    required this.descripcionExperiencia,
    this.terminos = true,
    this.estadoRegistro = true,
    this.fotosTrabajo = const [],
    this.fotosOperacion = const [],
  });

  final String nombreNegocio;
  final String experiencia;
  final String descripcionExperiencia;
  final bool terminos;
  final bool estadoRegistro;
  final List<String> fotosTrabajo;
  final List<String> fotosOperacion;

  Map<String, dynamic> toJson() => {
        'nombre_negocio': nombreNegocio,
        'experiencia': experiencia,
        'descripcion_experiencia': descripcionExperiencia,
        'terminos': terminos,
        'estado_registro': estadoRegistro,
        'fotos_trabajo': fotosTrabajo,
        'fotos_operacion': fotosOperacion,
      };
}

class BusinessUpsertResult {
  const BusinessUpsertResult({
    required this.idNegocio,
    this.token = '',
  });

  final int idNegocio;
  final String token;

  factory BusinessUpsertResult.fromJson(Map<String, dynamic> json) {
    final data = json['data'];
    int id = 0;
    if (data is Map<String, dynamic>) {
      final raw = data['id_negocio'];
      if (raw is int) {
        id = raw;
      } else if (raw is String) {
        id = int.tryParse(raw) ?? 0;
      }
    }
    return BusinessUpsertResult(
      idNegocio: id,
      token: (json['token'] ?? '').toString(),
    );
  }
}
