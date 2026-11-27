enum RolUsuario { usuario, admin }

class Usuario {
  final String id;
  final String hogarId;
  final String nombre;
  final String correo;
  final RolUsuario rol;
  final String nombreHogar;
  final String codigoFamiliar;

  const Usuario({
    required this.id,
    required this.hogarId,
    required this.nombre,
    required this.correo,
    required this.rol,
    required this.nombreHogar,
    required this.codigoFamiliar,
  });

  bool get esAdmin => rol == RolUsuario.admin;
}