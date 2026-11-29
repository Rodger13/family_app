import 'package:flutter/foundation.dart';
import 'package:supabase_flutter/supabase_flutter.dart';
import '../models/usuario.dart';
import 'hogar_service.dart';

class AuthService {
  AuthService._();
  static final AuthService instance = AuthService._();

  final _supabase = Supabase.instance.client;
  final ValueNotifier<Usuario?> _usuarioActual = ValueNotifier<Usuario?>(null);

  ValueListenable<Usuario?> get cambiosUsuario => _usuarioActual;
  Usuario? get usuarioActual => _usuarioActual.value;

  Future<Usuario> iniciarSesion({
    required String correo,
    required String contrasena,
  }) async {
    final respuesta = await _supabase.auth.signInWithPassword(
      email: correo.trim(),
      password: contrasena,
    );

    final user = respuesta.user;
    if (user == null) {
      throw Exception('No se pudo iniciar sesión.');
    }

    final data = await _supabase
        .from('miembros')
        .select('id, hogar_id, nombre, correo, rol, hogares(nombre, codigo_familiar)')
        .eq('id', user.id)
        .single();

    final hogar = data['hogares'] as Map<String, dynamic>;

    final usuario = Usuario(
      id: data['id'] as String,
      hogarId: data['hogar_id'] as String,
      nombre: data['nombre'] as String,
      correo: data['correo'] as String,
      rol: data['rol'] == 'admin' ? RolUsuario.admin : RolUsuario.usuario,
      nombreHogar: hogar['nombre'] as String,
      codigoFamiliar: hogar['codigo_familiar'] as String,
    );

    _usuarioActual.value = usuario;
    await HogarService.instance.iniciar(usuario.hogarId);
    return usuario;
  }

  Future<bool> restaurarSesion() async {
    final user = _supabase.auth.currentUser;
    if (user == null) return false;

    try {
      final data = await _supabase
          .from('miembros')
          .select('id, hogar_id, nombre, correo, rol, hogares(nombre, codigo_familiar)')
          .eq('id', user.id)
          .single();

      final hogar = data['hogares'] as Map<String, dynamic>;

      final usuario = Usuario(
        id: data['id'] as String,
        hogarId: data['hogar_id'] as String,
        nombre: data['nombre'] as String,
        correo: data['correo'] as String,
        rol: data['rol'] == 'admin' ? RolUsuario.admin : RolUsuario.usuario,
        nombreHogar: hogar['nombre'] as String,
        codigoFamiliar: hogar['codigo_familiar'] as String,
      );

      _usuarioActual.value = usuario;
      await HogarService.instance.iniciar(usuario.hogarId);
      return true;
    } catch (_) {
      return false;
    }
  }

  Future<Usuario> registrarAdmin({
    required String nombre,
    required String correo,
    required String contrasena,
    required String nombreHogar,
    required String codigoFamiliar,
  }) async {
    final codigoNormalizado = codigoFamiliar.trim().toUpperCase();

    final respuesta = await _supabase.auth.signUp(
      email: correo.trim(),
      password: contrasena,
    );

    final user = respuesta.user;
    if (user == null) {
      throw Exception('No se pudo crear la cuenta.');
    }

    final hogar = await _supabase
        .from('hogares')
        .insert({
          'nombre': nombreHogar.trim(),
          'codigo_familiar': codigoNormalizado,
        })
        .select()
        .single();

    await _supabase.from('miembros').insert({
      'id': user.id,
      'hogar_id': hogar['id'],
      'nombre': nombre.trim(),
      'correo': correo.trim(),
      'rol': 'admin',
      'en_casa': true,
    });

    final usuario = Usuario(
      id: user.id,
      hogarId: hogar['id'] as String,
      nombre: nombre.trim(),
      correo: correo.trim(),
      rol: RolUsuario.admin,
      nombreHogar: hogar['nombre'] as String,
      codigoFamiliar: hogar['codigo_familiar'] as String,
    );

    _usuarioActual.value = usuario;
    await HogarService.instance.iniciar(usuario.hogarId);
    return usuario;
  }

  Future<Usuario> registrarUsuario({
    required String nombre,
    required String correo,
    required String contrasena,
    required String codigoFamiliar,
  }) async {
    final codigoNormalizado = codigoFamiliar.trim().toUpperCase();

    final respuesta = await _supabase.auth.signUp(
      email: correo.trim(),
      password: contrasena,
    );

    final user = respuesta.user;
    if (user == null) {
      throw Exception('No se pudo crear la cuenta.');
    }

    final hogar = await _supabase
        .from('hogares')
        .select()
        .eq('codigo_familiar', codigoNormalizado)
        .maybeSingle();

    if (hogar == null) {
      await _supabase.auth.signOut();
      throw Exception('No existe un hogar con el código $codigoNormalizado.');
    }

    await _supabase.from('miembros').insert({
      'id': user.id,
      'hogar_id': hogar['id'],
      'nombre': nombre.trim(),
      'correo': correo.trim(),
      'rol': 'usuario',
      'en_casa': true,
    });

    final usuario = Usuario(
      id: user.id,
      hogarId: hogar['id'] as String,
      nombre: nombre.trim(),
      correo: correo.trim(),
      rol: RolUsuario.usuario,
      nombreHogar: hogar['nombre'] as String,
      codigoFamiliar: hogar['codigo_familiar'] as String,
    );

    _usuarioActual.value = usuario;
    await HogarService.instance.iniciar(usuario.hogarId);
    return usuario;
  }

  Future<void> cerrarSesion() async {
    await HogarService.instance.detener();
    await _supabase.auth.signOut();
    _usuarioActual.value = null;
  }
}