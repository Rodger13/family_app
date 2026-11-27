class Miembro {
  final String id;
  final String nombre;
  final bool enCasa;
  final String? aviso;
  final bool tieneAudio;
  final String avatarId;
  final DateTime ultimaActualizacion;

  const Miembro({
    required this.id,
    required this.nombre,
    required this.enCasa,
    this.aviso,
    this.tieneAudio = false,
    this.avatarId = 'persona',
    required this.ultimaActualizacion,
  });

  bool get tieneAviso =>
      (aviso != null && aviso!.trim().isNotEmpty) || tieneAudio;

  Miembro copyWith({
    String? nombre,
    bool? enCasa,
    String? aviso,
    bool limpiarAviso = false,
    bool? tieneAudio,
    String? avatarId,
    DateTime? ultimaActualizacion,
  }) {
    return Miembro(
      id: id,
      nombre: nombre ?? this.nombre,
      enCasa: enCasa ?? this.enCasa,
      aviso: limpiarAviso ? null : (aviso ?? this.aviso),
      tieneAudio: tieneAudio ?? this.tieneAudio,
      avatarId: avatarId ?? this.avatarId,
      ultimaActualizacion: ultimaActualizacion ?? this.ultimaActualizacion,
    );
  }

  factory Miembro.fromJson(Map<String, dynamic> json) {
    return Miembro(
      id: json['id'] as String,
      nombre: json['nombre'] as String,
      enCasa: json['en_casa'] as bool? ?? false,
      aviso: json['aviso'] as String?,
      tieneAudio: json['tiene_audio'] as bool? ?? false,
      avatarId: json['avatar_id'] as String? ?? 'persona',
      ultimaActualizacion: DateTime.parse(json['ultima_actualizacion'] as String),
    );
  }

  Map<String, dynamic> toJson() => {
        'id': id,
        'nombre': nombre,
        'en_casa': enCasa,
        'aviso': aviso,
        'tiene_audio': tieneAudio,
        'avatar_id': avatarId,
        'ultima_actualizacion': ultimaActualizacion.toIso8601String(),
      };
}