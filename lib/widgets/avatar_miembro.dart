import 'package:flutter/material.dart';
import '../theme/app_colors.dart';

class AvatarOpcion {
  final String id;
  final IconData icono;
  final Color colorFondo;
  final Color colorIcono;

  const AvatarOpcion({
    required this.id,
    required this.icono,
    required this.colorFondo,
    required this.colorIcono,
  });
}

class AvatarCatalogo {
  AvatarCatalogo._();

  static const List<AvatarOpcion> opciones = [
    AvatarOpcion(
      id: 'persona',
      icono: Icons.person,
      colorFondo: Color(0xFF475569),
      colorIcono: AppColors.textPrimary,
    ),
    AvatarOpcion(
      id: 'sonrisa',
      icono: Icons.sentiment_satisfied_alt,
      colorFondo: Color(0xFF0369A1),
      colorIcono: Color(0xFFBAE6FD),
    ),
    AvatarOpcion(
      id: 'estrella',
      icono: Icons.star_rounded,
      colorFondo: Color(0xFF4338CA),
      colorIcono: Color(0xFFC7D2FE),
    ),
    AvatarOpcion(
      id: 'audifonos',
      icono: Icons.headphones_rounded,
      colorFondo: Color(0xFF0F766E),
      colorIcono: Color(0xFF99F6E4),
    ),
    AvatarOpcion(
      id: 'rayo',
      icono: Icons.bolt_rounded,
      colorFondo: Color(0xFFB45309),
      colorIcono: Color(0xFFFDE68A),
    ),
    AvatarOpcion(
      id: 'mascota',
      icono: Icons.pets_rounded,
      colorFondo: Color(0xFF9D174D),
      colorIcono: Color(0xFFFBCFE8),
    ),
    AvatarOpcion(
      id: 'cohete',
      icono: Icons.rocket_launch_rounded,
      colorFondo: Color(0xFF6D28D9),
      colorIcono: Color(0xFFDDD6FE),
    ),
    AvatarOpcion(
      id: 'cafe',
      icono: Icons.coffee_rounded,
      colorFondo: Color(0xFF15803D),
      colorIcono: Color(0xFFBBF7D0),
    ),
  ];

  static AvatarOpcion obtenerPorId(String id) {
    return opciones.firstWhere(
      (op) => op.id == id,
      orElse: () => opciones.first,
    );
  }
}

class AvatarMiembro extends StatelessWidget {
  final String avatarId;
  final String? avatarUrl;
  final double tamano;

  const AvatarMiembro({
    super.key,
    required this.avatarId,
    this.avatarUrl,
    this.tamano = 56,
  });

  Widget _construirIcono(AvatarOpcion opcion) {
    return Container(
      width: tamano,
      height: tamano,
      decoration: BoxDecoration(
        color: opcion.colorFondo,
        shape: BoxShape.circle,
      ),
      child: Icon(
        opcion.icono,
        color: opcion.colorIcono,
        size: tamano * 0.58,
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final opcion = AvatarCatalogo.obtenerPorId(avatarId);
    final urlLimpia = avatarUrl?.trim();

    if (urlLimpia == null || urlLimpia.isEmpty) {
      return _construirIcono(opcion);
    }

    return SizedBox(
      width: tamano,
      height: tamano,
      child: ClipOval(
        child: Image.network(
          urlLimpia,
          width: tamano,
          height: tamano,
          fit: BoxFit.cover,
          loadingBuilder: (context, child, progreso) {
            if (progreso == null) return child;
            return _construirIcono(opcion);
          },
          errorBuilder: (_, __, ___) => _construirIcono(opcion),
        ),
      ),
    );
  }
}