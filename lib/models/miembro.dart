class Miembro {
  final String id;
  final String nombre;
  final String correo;
  final String rol;
  final bool enCasa;
  final String? aviso;
  final bool tieneAudio;
  final String avatarId;
  final DateTime ultimaActualizacion;
  final String? avatarUrl;
  final String? audioUrl;

  const Miembro({
    required this.id,
    required this.nombre,
    this.correo = '',
    this.rol = 'usuario',
    required this.enCasa,
    this.aviso,
    this.tieneAudio = false,
    this.avatarId = 'persona',
    required this.ultimaActualizacion,
    this.avatarUrl,
    this.audioUrl,
  });

  bool get esAdmin => rol == 'admin';
  bool get tieneAviso =>
      (aviso != null && aviso!.trim().isNotEmpty) || tieneAudio;

  Miembro copyWith({
    String? nombre,
    String? correo,
    String? rol,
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
      correo: correo ?? this.correo,
      rol: rol ?? this.rol,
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
      correo: (json['correo'] as String?) ?? '',
      rol: (json['rol'] as String?) ?? 'usuario',
      enCasa: json['en_casa'] as bool? ?? false,
      aviso: json['aviso'] as String?,
      tieneAudio: json['tiene_audio'] as bool? ?? false,
      avatarId: json['avatar_id'] as String? ?? 'persona',
      ultimaActualizacion: DateTime.parse(json['ultima_actualizacion'] as String),
      avatarUrl: json['avatar_url'] as String?,
      audioUrl: json['audio_url'] as String?,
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