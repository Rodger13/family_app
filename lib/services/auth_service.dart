import 'package:flutter/foundation.dart';
import '../models/usuario.dart';

class AuthService {
  AuthService._();
  static final AuthService instance = AuthService._();

  final ValueNotifier<Usuario?> _usuarioActual = ValueNotifier<Usuario?>(null);

  ValueListenable<Usuario?> get cambiosUsuario => _usuarioActual;
  Usuario? get usuarioActual => _usuarioActual.value;

  Future<Usuario> iniciarSesion({
    required String correo,
    required String contrasena,
  }) async {
    await Future.delayed(const Duration(milliseconds: 400));

    final usuario = Usuario(
      id: 'm1',
      nombre: 'Roger',
      correo: correo,
      rol: RolUsuario.admin,
      nombreHogar: 'Casa Familia Paco',
      codigoFamiliar: 'FAMILY-2026',
    );

    _usuarioActual.value = usuario;
    return usuario;
  }

  Future<Usuario> registrarUsuario({
    required String nombre,
    required String correo,
    required String contrasena,
    required String codigoFamiliar,
  }) async {
    await Future.delayed(const Duration(milliseconds: 400));

    final usuario = Usuario(
      id: DateTime.now().millisecondsSinceEpoch.toString(),
      nombre: nombre,
      correo: correo,
      rol: RolUsuario.usuario,
      nombreHogar: 'Casa Familia Paco',
      codigoFamiliar: codigoFamiliar,
    );

    _usuarioActual.value = usuario;
    return usuario;
  }

  Future<Usuario> registrarAdmin({
    required String nombre,
    required String correo,
    required String contrasena,
    required String nombreHogar,
    required String codigoFamiliar,
  }) async {
    await Future.delayed(const Duration(milliseconds: 400));

    final usuario = Usuario(
      id: 'm1',
      nombre: nombre,
      correo: correo,
      rol: RolUsuario.admin,
      nombreHogar: nombreHogar,
      codigoFamiliar: codigoFamiliar,
    );

    _usuarioActual.value = usuario;
    return usuario;
  }

  void cerrarSesion() {
    _usuarioActual.value = null;
  }
}