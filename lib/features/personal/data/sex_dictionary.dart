enum Sex {
  masculino,
  femenino,
  no_asignado,
  desconocido,
  otro,
}

/// Mapeo corto (UI) ↔ valor de backend, igual que Proveedores V2.
class SexDictionary {
  static const labels = {
    Sex.masculino: 'M',
    Sex.femenino: 'F',
    Sex.otro: 'O',
    Sex.no_asignado: 'NA',
    Sex.desconocido: 'D',
  };

  static Sex fromBackend(String value) {
    final normalized = value.trim().toLowerCase();
    for (final sex in Sex.values) {
      if (sex.name == normalized || sex.name.replaceAll('_', ' ') == normalized) {
        return sex;
      }
    }
    return Sex.no_asignado;
  }

  static Sex fromShort(String shortLabel) {
    return labels.entries
        .firstWhere(
          (e) => e.value == shortLabel,
          orElse: () => const MapEntry(Sex.no_asignado, 'NA'),
        )
        .key;
  }

  static String shortLabel(Sex sex) => labels[sex] ?? 'NA';

  /// Valor que espera el API (`masculino`, `femenino`, …).
  static String toBackend(Sex sex) => sex.name;

  /// Como `getAllLabels(exclude: [desconocido, no_asignado, otro])` en V2.
  static List<String> selectableShortLabels() {
    return [
      labels[Sex.masculino]!,
      labels[Sex.femenino]!,
    ];
  }

  static List<String> getAllLabels({List<Sex>? exclude}) {
    if (exclude != null) {
      final excluded = exclude.map(shortLabel).toSet();
      return labels.values.where((v) => !excluded.contains(v)).toList();
    }
    return labels.values.toList();
  }
}
