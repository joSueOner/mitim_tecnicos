class BankInfo {
  const BankInfo({
    this.idCuentaBancaria = 0,
    this.idNegocio = 0,
    this.titular = '',
    this.nombreBanco = '',
    this.tipoCuenta = '',
    this.numeroCuenta = '',
  });

  final int idCuentaBancaria;
  final int idNegocio;
  final String titular;
  final String nombreBanco;
  final String tipoCuenta;
  final String numeroCuenta;

  factory BankInfo.fromJson(Map<String, dynamic> json) {
    final source = json['data'] is Map<String, dynamic>
        ? json['data'] as Map<String, dynamic>
        : json;
    return BankInfo(
      idCuentaBancaria: _asInt(source['id_cuenta_bancaria']),
      idNegocio: _asInt(source['id_negocio']),
      titular: (source['titular'] ?? '').toString(),
      nombreBanco: (source['nombre_banco'] ?? '').toString(),
      tipoCuenta: (source['tipo_cuenta'] ?? '').toString(),
      numeroCuenta: (source['numero_cuenta'] ?? '').toString(),
    );
  }

  bool get hasData =>
      titular.isNotEmpty || nombreBanco.isNotEmpty || numeroCuenta.isNotEmpty;

  static int _asInt(dynamic value) {
    if (value is int) return value;
    if (value is String) return int.tryParse(value) ?? 0;
    return 0;
  }
}

class BankUpsertRequest {
  const BankUpsertRequest({
    required this.titular,
    required this.nombreBanco,
    required this.tipoCuenta,
    required this.numeroCuenta,
  });

  final String titular;
  final String nombreBanco;
  final String tipoCuenta;
  final String numeroCuenta;

  Map<String, dynamic> toJson() => {
        'titular': titular,
        'nombre_banco': nombreBanco,
        'tipo_cuenta': tipoCuenta,
        'numero_cuenta': numeroCuenta,
      };
}
