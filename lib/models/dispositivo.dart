enum TipoDispositivo { celular, tv, impresora, otro }

class Dispositivo {
  final String id;
  final String nombre;
  final String ip;
  final TipoDispositivo tipo;
  final String? miembroId;

  const Dispositivo({
    required this.id,
    required this.nombre,
    required this.ip,
    required this.tipo,
    this.miembroId,
  });

  bool get esIgnorado => miembroId == null;

  Dispositivo copyWith({
    String? nombre,
    String? ip,
    TipoDispositivo? tipo,
    String? miembroId,
    bool marcarIgnorado = false,
  }) {
    return Dispositivo(
      id: id,
      nombre: nombre ?? this.nombre,
      ip: ip ?? this.ip,
      tipo: tipo ?? this.tipo,
      miembroId: marcarIgnorado ? null : (miembroId ?? this.miembroId),
    );
  }

  static TipoDispositivo _parseTipo(String? valor) {
    switch (valor) {
      case 'celular':
        return TipoDispositivo.celular;
      case 'tv':
        return TipoDispositivo.tv;
      case 'impresora':
        return TipoDispositivo.impresora;
      default:
        return TipoDispositivo.otro;
    }
  }

  factory Dispositivo.fromJson(Map<String, dynamic> json) {
    return Dispositivo(
      id: json['id'] as String,
      nombre: json['nombre'] as String,
      ip: json['ip'] as String,
      tipo: _parseTipo(json['tipo'] as String?),
      miembroId: json['miembro_id'] as String?,
    );
  }
}