enum TipoDispositivo { celular, tv, impresora, otro }

class Dispositivo {
  final String id;
  final String nombre;
  final String ip;
  final TipoDispositivo tipo;
  final String? miembroId; // null significa "Ignorado"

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
}