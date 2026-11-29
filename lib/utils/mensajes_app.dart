import 'dart:async';
import 'package:flutter/material.dart';
import 'package:supabase_flutter/supabase_flutter.dart';
import '../theme/app_colors.dart';

class MensajesApp {
  MensajesApp._();

  static String traducirError(Object error) {
    if (error is AuthException) {
      final msg = error.message.toLowerCase();

      if (msg.contains('invalid login credentials')) {
        return 'Correo o contraseña incorrectos.';
      }
      if (msg.contains('email not confirmed')) {
        return 'Tu correo aún no está confirmado. Revisa tu bandeja de entrada.';
      }
      if (msg.contains('already registered') ||
          msg.contains('already been registered')) {
        return 'Este correo ya está registrado. Intenta iniciar sesión.';
      }
      if (msg.contains('password should be at least')) {
        return 'La contraseña debe tener al menos 6 caracteres.';
      }
      if (msg.contains('invalid format') ||
          msg.contains('unable to validate email')) {
        return 'El formato del correo electrónico no es válido.';
      }
      if (msg.contains('rate limit') ||
          msg.contains('too many requests') ||
          msg.contains('security purposes')) {
        return 'Demasiados intentos seguidos. Espera un momento y vuelve a intentar.';
      }
      if (msg.contains('user not found')) {
        return 'No existe una cuenta con ese correo.';
      }
      if (msg.contains('network') || msg.contains('failed to fetch')) {
        return 'Sin conexión a internet. Verifica tu red e intenta de nuevo.';
      }
      return 'No se pudo completar la autenticación. Intenta nuevamente.';
    }

    if (error is PostgrestException) {
      final codigo = error.code ?? '';
      final msg = error.message.toLowerCase();

      if (codigo == '23505') {
        return 'Ese dato ya está registrado.';
      }
      if (codigo == '42501' || msg.contains('row-level security')) {
        return 'No tienes permisos para realizar esta acción.';
      }
      if (codigo == 'PGRST116') {
        return 'No se encontró la información solicitada.';
      }
      return 'Error al comunicarse con la base de datos. Intenta otra vez.';
    }

    if (error is StorageException) {
      final msg = error.message.toLowerCase();

      if (msg.contains('payload too large') || msg.contains('maximum')) {
        return 'El archivo es demasiado pesado. Intenta con uno más ligero.';
      }
      if (msg.contains('mime type') || msg.contains('not supported')) {
        return 'Formato de archivo no compatible.';
      }
      if (msg.contains('row-level security') || msg.contains('unauthorized')) {
        return 'No tienes permiso para subir este archivo.';
      }
      return 'No se pudo subir el archivo. Verifica tu conexión.';
    }

    if (error is TimeoutException) {
      return 'La conexión tardó demasiado. Intenta de nuevo.';
    }

    final texto = error.toString();
    final textoLower = texto.toLowerCase();

    if (textoLower.contains('socketexception') ||
        textoLower.contains('failed host lookup') ||
        textoLower.contains('failed to fetch') ||
        textoLower.contains('clientexception') ||
        textoLower.contains('connection refused') ||
        textoLower.contains('network is unreachable')) {
      return 'Sin conexión a internet. Revisa tu Wi-Fi o datos móviles.';
    }

    // Conserva excepciones propias escritas en español (ej. código de hogar inválido)
    if (texto.startsWith('Exception: ')) {
      final limpio = texto.replaceFirst('Exception: ', '').trim();
      if (limpio.isNotEmpty) return limpio;
    }

    return 'Ocurrió un error inesperado. Intenta nuevamente.';
  }

  static void exito(BuildContext context, String mensaje) {
    _mostrar(
      context,
      mensaje: mensaje,
      fondo: AppColors.statusInBg,
      texto: AppColors.statusInText,
      icono: Icons.check_circle_outline_rounded,
    );
  }

  static void error(BuildContext context, Object error) {
    final mensaje = error is String ? error : traducirError(error);
    _mostrar(
      context,
      mensaje: mensaje,
      fondo: AppColors.statusOutBg,
      texto: AppColors.statusOutText,
      icono: Icons.error_outline_rounded,
      duracion: const Duration(seconds: 4),
    );
  }

  static void info(BuildContext context, String mensaje) {
    _mostrar(
      context,
      mensaje: mensaje,
      fondo: AppColors.surface,
      texto: AppColors.textPrimary,
      icono: Icons.info_outline_rounded,
    );
  }

  static void _mostrar(
    BuildContext context, {
    required String mensaje,
    required Color fondo,
    required Color texto,
    required IconData icono,
    Duration duracion = const Duration(seconds: 3),
  }) {
    if (!context.mounted) return;
    final messenger = ScaffoldMessenger.of(context);
    messenger.hideCurrentSnackBar();
    messenger.showSnackBar(
      SnackBar(
        content: Row(
          children: [
            Icon(icono, color: texto, size: 20),
            const SizedBox(width: 10),
            Expanded(
              child: Text(
                mensaje,
                style: TextStyle(
                  color: texto,
                  fontSize: 13,
                  fontWeight: FontWeight.w500,
                ),
              ),
            ),
          ],
        ),
        backgroundColor: fondo,
        behavior: SnackBarBehavior.floating,
        margin: const EdgeInsets.fromLTRB(16, 0, 16, 16),
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(12),
        ),
        duration: duracion,
      ),
    );
  }
}