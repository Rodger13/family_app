enum RolUsuario { usuario, admin }

class Usuario {
  final String id;
  final String nombre;
  final String correo;
  final RolUsuario rol;
  final String nombreHogar;
  final String codigoFamiliar;

  const Usuario({
    required this.id,
    required this.nombre,
    required this.correo,
    required this.rol,
    required this.nombreHogar,
    required this.codigoFamiliar,
  });

  bool get esAdmin => rol == RolUsuario.admin;

  factory Usuario.fromJson(Map<String, dynamic> json) {
    return Usuario(
      id: json['id'] as String,
      nombre: json['nombre'] as String,
      correo: json['correo'] as String,
      rol: json['rol'] == 'admin' ? RolUsuario.admin : RolUsuario.usuario,
      nombreHogar: json['nombre_hogar'] as String,
      codigoFamiliar: json['codigo_familiar'] as String,
    );
  }

  Map<String, dynamic> toJson() => {
        'id': id,
        'nombre': nombre,
        'correo': correo,
        'rol': esAdmin ? 'admin' : 'usuario',
        'nombre_hogar': nombreHogar,
        'codigo_familiar': codigoFamiliar,
      };
}