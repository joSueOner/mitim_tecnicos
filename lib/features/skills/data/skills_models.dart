class SkillCategory {
  const SkillCategory({
    required this.id,
    required this.nombre,
    this.items = const [],
  });

  final int id;
  final String nombre;
  final List<SkillItem> items;

  factory SkillCategory.fromJson(Map<String, dynamic> json) {
    final items = <SkillItem>[];
    final raw = json['tbl_tipo_categorias_servicios'];
    if (raw is List) {
      for (final item in raw) {
        if (item is Map<String, dynamic>) {
          items.add(SkillItem.fromJson(item));
        }
      }
    }
    return SkillCategory(
      id: _asInt(json['id_categoria_servicio']),
      nombre: (json['nombre_categoria'] ?? '').toString(),
      items: items,
    );
  }

  static int _asInt(dynamic value) {
    if (value is int) return value;
    if (value is String) return int.tryParse(value) ?? 0;
    return 0;
  }
}

class SkillItem {
  const SkillItem({
    required this.id,
    required this.nombre,
  });

  final int id;
  final String nombre;

  factory SkillItem.fromJson(Map<String, dynamic> json) {
    final service = json['tbl_tipo_servicio'];
    final nombre = service is Map<String, dynamic>
        ? (service['nombre_servicio'] ?? '').toString()
        : '';
    return SkillItem(
      id: SkillCategory._asInt(json['id_tipo_categoria_servicio']),
      nombre: nombre,
    );
  }
}
