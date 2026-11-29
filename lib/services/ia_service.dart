import 'dart:convert';
import 'package:flutter/foundation.dart';
import 'package:supabase_flutter/supabase_flutter.dart';
import '../models/miembro.dart';

class IaService {
  IaService._();
  static final IaService instance = IaService._();

  final _supabase = Supabase.instance.client;

  Future<String?> generarResumen({
    required String usuarioActual,
    required String nombreHogar,
    required List<Miembro> miembros,
  }) async {
    final ahora = DateTime.now();
    final horaLocal =
        '${ahora.hour.toString().padLeft(2, '0')}:${ahora.minute.toString().padLeft(2, '0')}';

    final payload = {
      'usuario': usuarioActual,
      'hogar': nombreHogar,
      'hora_local': horaLocal,
      'miembros': miembros
          .map((m) => {
                'nombre': m.nombre,
                'en_casa': m.enCasa,
                'aviso': m.aviso,
                'tiene_audio': m.tieneAudio,
              })
          .toList(),
    };

    try {
      final respuesta = await _supabase.functions
          .invoke('asistente-ia', body: payload)
          .timeout(const Duration(seconds: 15));

      final raw = respuesta.data;
      final data = raw is String ? jsonDecode(raw) : raw;

      if (data is Map<String, dynamic>) {
        final resumen = data['resumen']?.toString().trim();
        if (resumen != null && resumen.isNotEmpty) {
          return resumen;
        }
      }
      return null;
    } catch (e) {
      debugPrint('Error llamando a Edge Function asistente-ia: $e');
      return null;
    }
  }
}