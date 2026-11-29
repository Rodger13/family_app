import 'dart:async';
import 'package:flutter/foundation.dart';
import 'package:supabase_flutter/supabase_flutter.dart';
import '../models/miembro.dart';
import 'auth_service.dart';
import 'wifi_service.dart';
import 'ia_service.dart';
import 'audio_service.dart';

typedef JsonMap = Map<String, dynamic>;

class HogarService {
  HogarService._();
  static final HogarService instance = HogarService._();

  final _supabase = Supabase.instance.client;

  final ValueNotifier<List<Miembro>> _miembros = ValueNotifier<List<Miembro>>([]);
  final ValueNotifier<String?> _wifiHogar = ValueNotifier<String?>(null);
  final ValueNotifier<String> _resumenIA = ValueNotifier<String>(
    'Cargando estado del hogar...',
  );
  final ValueNotifier<bool> _cargandoIA = ValueNotifier<bool>(false);
  Timer? _debounceIA;
  String? _ultimaFirmaIA;

  ValueListenable<bool> get cambiosCargandoIA => _cargandoIA;

  StreamSubscription<List<JsonMap>>? _subHogar;
  StreamSubscription<List<JsonMap>>? _subMiembros;
  String? _hogarIdActual;

  ValueListenable<List<Miembro>> get cambiosMiembros => _miembros;
  ValueListenable<String?> get cambiosWifiHogar => _wifiHogar;
  ValueListenable<String> get cambiosResumenIA => _resumenIA;

  List<Miembro> get miembros => _miembros.value;
  String? get wifiHogar => _wifiHogar.value;
  int get cantidadFuera => _miembros.value.where((m) => !m.enCasa).length;
  bool get todosEnCasa => cantidadFuera == 0;

  Future<void> iniciar(String hogarId) async {
    await detener();
    _hogarIdActual = hogarId;

    await _cargarDatos();

    _subHogar = _supabase
        .from('hogares')
        .stream(primaryKey: ['id'])
        .eq('id', hogarId)
        .listen((filas) {
      if (filas.isNotEmpty) {
        _wifiHogar.value = filas.first['wifi_ssid'] as String?;
        WifiService.instance.verificarAhora(solicitarPermiso: false);
      }
    });

    _subMiembros = _supabase
        .from('miembros')
        .stream(primaryKey: ['id'])
        .eq('hogar_id', hogarId)
        .order('nombre', ascending: true)
        .listen((filas) {
      _miembros.value = filas.map(Miembro.fromJson).toList();
      _actualizarResumenIA();
    });

    final usuarioId = AuthService.instance.usuarioActual?.id;
    if (usuarioId != null) {
      await WifiService.instance.iniciarMonitoreo(
        obtenerWifiHogar: () => _wifiHogar.value,
        onCambioPresencia: (enCasa) => actualizarPresencia(
          miembroId: usuarioId,
          enCasa: enCasa,
        ),
      );
    }
  }

  Future<void> detener() async {
    await WifiService.instance.detenerMonitoreo();
    await _subHogar?.cancel();
    await _subMiembros?.cancel();
    await AudioService.instance.detenerReproduccion();
    _subHogar = null;
    _subMiembros = null;
    _hogarIdActual = null;
    _wifiHogar.value = null;
    _miembros.value = [];
    _debounceIA?.cancel();
    _debounceIA = null;
    _ultimaFirmaIA = null;
    _cargandoIA.value = false;
  }

  Future<void> _cargarDatos() async {
    final hogarId = _hogarIdActual;
    if (hogarId == null) return;

    final filaHogar = await _supabase
        .from('hogares')
        .select('wifi_ssid')
        .eq('id', hogarId)
        .maybeSingle();

    _wifiHogar.value = filaHogar?['wifi_ssid'] as String?;

    final filasMiembros = await _supabase
        .from('miembros')
        .select()
        .eq('hogar_id', hogarId)
        .order('nombre', ascending: true);

    _miembros.value = filasMiembros.map(Miembro.fromJson).toList();
    _actualizarResumenIA();
  }

  Miembro? miembroPorId(String id) {
    final encontrado = _miembros.value.where((m) => m.id == id);
    return encontrado.isNotEmpty ? encontrado.first : null;
  }

  Future<void> guardarWifiHogar(String ssid) async {
    final hogarId = _hogarIdActual;
    if (hogarId == null) return;

    final ssidLimpio = ssid.trim();
    await _supabase
        .from('hogares')
        .update({'wifi_ssid': ssidLimpio})
        .eq('id', hogarId);

    _wifiHogar.value = ssidLimpio;
    await WifiService.instance.verificarAhora(solicitarPermiso: false);
  }

  Future<String> subirNotaVoz({
    required String miembroId,
    required Uint8List bytes,
    String extension = 'm4a',
  }) async {
    final ext = extension.toLowerCase();
    final contentType = ext == 'webm' ? 'audio/webm' : 'audio/mp4';
    final ruta = '$miembroId/nota_voz.$ext';

    await _supabase.storage.from('audios').uploadBinary(
      ruta,
      bytes,
      fileOptions: FileOptions(
        upsert: true,
        contentType: contentType,
      ),
    );

    final urlBase = _supabase.storage.from('audios').getPublicUrl(ruta);
    return '$urlBase?v=${DateTime.now().millisecondsSinceEpoch}';
  }

  Future<void> publicarAviso({
    required String miembroId,
    String? texto,
    bool tieneAudio = false,
    String? audioUrl,
  }) async {
    final textoLimpio = (texto == null || texto.trim().isEmpty)
        ? null
        : texto.trim();

    await _supabase.from('miembros').update({
      'aviso': textoLimpio,
      'tiene_audio': tieneAudio,
      'audio_url': tieneAudio ? audioUrl : null,
      'ultima_actualizacion': DateTime.now().toIso8601String(),
    }).eq('id', miembroId);
  }

  Future<void> actualizarPresencia({
    required String miembroId,
    required bool enCasa,
  }) async {
    final actual = miembroPorId(miembroId);
    if (actual != null && actual.enCasa == enCasa) return;

    await _supabase.from('miembros').update({
      'en_casa': enCasa,
      'ultima_actualizacion': DateTime.now().toIso8601String(),
    }).eq('id', miembroId);
  }

  Future<void> alternarPresencia(String miembroId) async {
    final actual = miembroPorId(miembroId);
    if (actual == null) return;

    await actualizarPresencia(
      miembroId: miembroId,
      enCasa: !actual.enCasa,
    );
  }

Future<void> actualizarAvatar({
    required String miembroId,
    required String avatarId,
  }) async {
    await _supabase.from('miembros').update({
      'avatar_id': avatarId,
      'avatar_url': null,
    }).eq('id', miembroId);
  }

  Future<String> subirFotoPerfil({
    required String miembroId,
    required Uint8List bytes,
    String extension = 'jpg',
  }) async {
    final ext = extension.toLowerCase();
    final contentType = ext == 'png'
        ? 'image/png'
        : ext == 'webp'
            ? 'image/webp'
            : 'image/jpeg';

    final ruta = '$miembroId/avatar.$ext';

    await _supabase.storage.from('avatares').uploadBinary(
      ruta,
      bytes,
      fileOptions: FileOptions(
        upsert: true,
        contentType: contentType,
      ),
    );

    final urlBase = _supabase.storage.from('avatares').getPublicUrl(ruta);
    final urlConVersion = '$urlBase?v=${DateTime.now().millisecondsSinceEpoch}';

    await _supabase.from('miembros').update({
      'avatar_url': urlConVersion,
    }).eq('id', miembroId);

    return urlConVersion;
  }

  Future<void> cambiarRolMiembro({
    required String miembroId,
    required String nuevoRol,
  }) async {
    await _supabase.from('miembros').update({
      'rol': nuevoRol,
    }).eq('id', miembroId);
  }

  Future<void> eliminarMiembro(String miembroId) async {
    await _supabase.from('miembros').delete().eq('id', miembroId);
  }

  Future<void> escanearRed() async {
    await WifiService.instance.verificarAhora(solicitarPermiso: true);
    await _cargarDatos();
  }

  void _actualizarResumenIA({bool forzar = false}) {
    final usuarioActual = AuthService.instance.usuarioActual;
    final nombreActual = usuarioActual?.nombre ?? 'Familia';
    final nombreHogar = usuarioActual?.nombreHogar ?? 'Mi Hogar';
    final idActual = usuarioActual?.id;

    if (_miembros.value.isEmpty) {
      _resumenIA.value = 'Aún no hay miembros registrados en este hogar.';
      return;
    }

    // Solo vuelve a consultar a Gemini si cambia presencia o avisos
    final firma = _miembros.value
        .map((m) => '${m.id}|${m.enCasa}|${m.aviso ?? ''}|${m.tieneAudio}')
        .join(';;');

    if (!forzar && firma == _ultimaFirmaIA) return;
    _ultimaFirmaIA = firma;

    final resumenLocal = _generarResumenLocal(
      nombreActual: nombreActual,
      idActual: idActual,
    );
    
    _debounceIA?.cancel();
    if (forzar || _resumenIA.value == 'Cargando estado del hogar...') {
      _cargandoIA.value = true;
    }

    _debounceIA = Timer(
      forzar ? Duration.zero : const Duration(milliseconds: 1200),
      () async {
        _cargandoIA.value = true;
        try {
          final resumenIA = await IaService.instance.generarResumen(
            usuarioActual: nombreActual,
            nombreHogar: nombreHogar,
            miembros: _miembros.value,
          );

          if (_hogarIdActual == null) return;

          if (resumenIA != null && resumenIA.trim().isNotEmpty) {
            _resumenIA.value = resumenIA;
          } else {
            debugPrint('⚠️ Asistente IA devolvió null; usando respaldo local.');
            _resumenIA.value = resumenLocal;
          }
        } finally {
          _cargandoIA.value = false;
        }
      },
    );
  }

  Future<void> regenerarResumenIA() async {
    _actualizarResumenIA(forzar: true);
  }

  String _generarResumenLocal({
    required String nombreActual,
    required String? idActual,
  }) {
    final enCasa = _miembros.value.where((m) => m.enCasa).toList();
    final fuera = _miembros.value.where((m) => !m.enCasa).toList();

    if (fuera.isEmpty) {
      return '¡Hola $nombreActual! Todos están en casa. Ya pueden asegurar la puerta tranquilos.';
    }

    final usuarioEstaFuera = fuera.any((m) => m.id == idActual);
    final otrosEnCasa =
        enCasa.where((m) => m.id != idActual).map((m) => m.nombre).toList();
    final otrosFuera =
        fuera.where((m) => m.id != idActual).map((m) => m.nombre).toList();

    final textoEnCasa = otrosEnCasa.isEmpty
        ? null
        : otrosEnCasa.length == 1
            ? '${otrosEnCasa.first} ya está en casa'
            : '${otrosEnCasa.join(' y ')} ya están en casa';

    if (usuarioEstaFuera) {
      if (otrosFuera.isEmpty) {
        return textoEnCasa != null
            ? '¡Hola $nombreActual! $textoEnCasa, solo faltas tú por llegar. Avísales cuando estés en camino.'
            : '¡Hola $nombreActual! Aún estás fuera de casa.';
      }
      final textoOtrosFuera = otrosFuera.join(' y ');
      return textoEnCasa != null
          ? '¡Hola $nombreActual! $textoEnCasa, pero tú y $textoOtrosFuera aún están fuera.'
          : '¡Hola $nombreActual! Tú y $textoOtrosFuera aún están fuera de casa.';
    }

    final verboFalta = otrosFuera.length == 1 ? 'falta' : 'faltan';
    final nombresFuera = otrosFuera.join(' y ');
    final prefijo = textoEnCasa != null
        ? '$textoEnCasa, pero aún $verboFalta $nombresFuera.'
        : 'Aún $verboFalta $nombresFuera.';

    return '¡Hola $nombreActual! $prefijo Mejor espera antes de asegurar la puerta.';
  }  
}