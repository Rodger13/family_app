import 'dart:async';
import 'package:flutter/foundation.dart';
import 'package:supabase_flutter/supabase_flutter.dart';
import '../models/dispositivo.dart';
import '../models/miembro.dart';
import 'auth_service.dart';
import 'wifi_service.dart';

typedef JsonMap = Map<String, dynamic>;

class HogarService {
  HogarService._();
  static final HogarService instance = HogarService._();

  final _supabase = Supabase.instance.client;

  final ValueNotifier<List<Miembro>> _miembros = ValueNotifier<List<Miembro>>([]);
  final ValueNotifier<List<Dispositivo>> _dispositivos =
      ValueNotifier<List<Dispositivo>>([]);
  final ValueNotifier<String?> _wifiHogar = ValueNotifier<String?>(null);
  final ValueNotifier<String> _resumenIA = ValueNotifier<String>(
    'Cargando estado del hogar...',
  );

  StreamSubscription<List<JsonMap>>? _subHogar;
  StreamSubscription<List<JsonMap>>? _subMiembros;
  StreamSubscription<List<JsonMap>>? _subDispositivos;
  String? _hogarIdActual;

  ValueListenable<List<Miembro>> get cambiosMiembros => _miembros;
  ValueListenable<List<Dispositivo>> get cambiosDispositivos => _dispositivos;
  ValueListenable<String?> get cambiosWifiHogar => _wifiHogar;
  ValueListenable<String> get cambiosResumenIA => _resumenIA;

  List<Miembro> get miembros => _miembros.value;
  List<Dispositivo> get dispositivos => _dispositivos.value;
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

    _subDispositivos = _supabase
        .from('dispositivos')
        .stream(primaryKey: ['id'])
        .eq('hogar_id', hogarId)
        .order('nombre', ascending: true)
        .listen((filas) {
      _dispositivos.value = filas.map(Dispositivo.fromJson).toList();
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
    await _subDispositivos?.cancel();
    _subHogar = null;
    _subMiembros = null;
    _subDispositivos = null;
    _hogarIdActual = null;
    _wifiHogar.value = null;
    _miembros.value = [];
    _dispositivos.value = [];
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

    final filasDispositivos = await _supabase
        .from('dispositivos')
        .select()
        .eq('hogar_id', hogarId)
        .order('nombre', ascending: true);

    _dispositivos.value = filasDispositivos.map(Dispositivo.fromJson).toList();

    _actualizarResumenIA();
  }

  String nombreMiembroPorId(String? miembroId) {
    if (miembroId == null) return 'Ignorado';
    final encontrado = _miembros.value.where((m) => m.id == miembroId);
    return encontrado.isNotEmpty ? encontrado.first.nombre : 'Ignorado';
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

  Future<void> publicarAviso({
    required String miembroId,
    String? texto,
    bool tieneAudio = false,
  }) async {
    final textoLimpio = (texto == null || texto.trim().isEmpty)
        ? null
        : texto.trim();

    await _supabase.from('miembros').update({
      'aviso': textoLimpio,
      'tiene_audio': tieneAudio,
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
    }).eq('id', miembroId);
  }

  Future<void> asignarDispositivo(
    String dispositivoId,
    String? miembroId,
  ) async {
    await _supabase.from('dispositivos').update({
      'miembro_id': miembroId,
    }).eq('id', dispositivoId);
  }

  Future<void> escanearRed() async {
    await WifiService.instance.verificarAhora(solicitarPermiso: true);
    await _cargarDatos();
  }

  void _actualizarResumenIA() {
    final usuarioActual = AuthService.instance.usuarioActual;
    final nombreActual = usuarioActual?.nombre ?? 'Familia';
    final idActual = usuarioActual?.id;

    if (_miembros.value.isEmpty) {
      _resumenIA.value = 'Aún no hay miembros registrados en este hogar.';
      return;
    }

    final enCasa = _miembros.value.where((m) => m.enCasa).toList();
    final fuera = _miembros.value.where((m) => !m.enCasa).toList();

    if (fuera.isEmpty) {
      _resumenIA.value =
          '¡Hola $nombreActual! Todos están en casa. Ya pueden asegurar la puerta tranquilos.';
      return;
    }

    final nombresFuera = fuera.map((m) => m.nombre).join(' y ');
    final otrosEnCasa =
        enCasa.where((m) => m.id != idActual).map((m) => m.nombre).toList();

    final prefijo = otrosEnCasa.isNotEmpty
        ? '${otrosEnCasa.join(' y ')} ya está en casa, pero aún falta $nombresFuera.'
        : 'Aún falta $nombresFuera.';

    _resumenIA.value =
        '¡Hola $nombreActual! $prefijo Mejor espera antes de asegurar la puerta.';
  }
}