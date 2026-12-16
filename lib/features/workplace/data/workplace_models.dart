class GeoArea {
  const GeoArea({
    required this.id,
    required this.nombre,
    this.idTipo = 0,
    this.idNivel = 0,
    this.isSelected = false,
  });

  final int id;
  final String nombre;
  final int idTipo;
  final int idNivel;
  final bool isSelected;

  GeoArea copyWith({bool? isSelected}) {
    return GeoArea(
      id: id,
      nombre: nombre,
      idTipo: idTipo,
      idNivel: idNivel,
      isSelected: isSelected ?? this.isSelected,
    );
  }

  @override
  bool operator ==(Object other) =>
      identical(this, other) || other is GeoArea && other.id == id;

  @override
  int get hashCode => id.hashCode;

  factory GeoArea.fromJson(Map<String, dynamic> json) {
    return GeoArea(
      id: _asInt(json['id_distribucion_geografica']),
      nombre: (json['nombre'] ?? '').toString(),
      idTipo: _asInt(json['id_tipo_distribucion_geografica']),
      idNivel: _asInt(json['id_nivel_distribucion']),
    );
  }

  Map<String, dynamic> toJson() => {
        'id_distribucion_geografica': id,
        'nombre': nombre,
        'id_tipo_distribucion_geografica': idTipo,
        'id_nivel_distribucion': idNivel,
      };

  static int _asInt(dynamic value) {
    if (value is int) return value;
    if (value is String) return int.tryParse(value) ?? 0;
    return 0;
  }
}

class WorkZoneInfo {
  const WorkZoneInfo({
    this.provincia,
    this.distrito,
    this.corregimientos = const [],
  });

  final GeoArea? provincia;
  final GeoArea? distrito;
  final List<GeoArea> corregimientos;

  factory WorkZoneInfo.fromJson(Map<String, dynamic> json) {
    GeoArea? provincia;
    GeoArea? distrito;
    final items = <GeoArea>[];

    final p = json['provincia'];
    if (p is Map<String, dynamic>) {
      provincia = GeoArea.fromJson(p);
    }
    final d = json['distrito'];
    if (d is Map<String, dynamic>) {
      distrito = GeoArea.fromJson(d);
    }

    final data = json['data'];
    if (data is List) {
      for (final item in data) {
        if (item is! Map<String, dynamic>) continue;
        final nested = item['tbl_distribucion_geografica'];
        if (nested is Map<String, dynamic>) {
          items.add(GeoArea.fromJson(nested));
        } else {
          items.add(
            GeoArea(
              id: GeoArea._asInt(item['id_distribucion_geografica']),
              nombre: '',
            ),
          );
        }
      }
    }

    return WorkZoneInfo(
      provincia: provincia,
      distrito: distrito,
      corregimientos: items.where((e) => e.id > 0).toList(),
    );
  }

  bool get hasData => corregimientos.isNotEmpty || provincia != null;
}
