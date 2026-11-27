import 'package:flutter/foundation.dart';
import '../models/dispositivo.dart';
import '../models/miembro.dart';

class HogarService {
  HogarService._() {
    _actualizarResumenIA();
  }

  static final HogarService instance = HogarService._();

  final ValueNotifier<List<Miembro>> _miembros = ValueNotifier<List<Miembro>>([
    Miembro(
      id: 'm1',
      nombre: 'Roger',
      enCasa: true,
      ultimaActualizacion: DateTime.now(),
    ),
    Miembro(
      id: 'm2',
      nombre: 'Papá Felix',
      enCasa: true,
      ultimaActualizacion: DateTime.now(),
    ),
    Miembro(
      id: 'm3',
      nombre: 'Marine',
      enCasa: false,
      aviso: 'Llego tarde por el tráfico, guárdenme cena.',
      ultimaActualizacion: DateTime.now(),
    ),
  ]);

  final ValueNotifier<List<Dispositivo>> _dispositivos =
      ValueNotifier<List<Dispositivo>>([
    const Dispositivo(
      id: 'd1',
      nombre: 'POCO-F6',
      ip: '192.168.1.15',
      tipo: TipoDispositivo.celular,
      miembroId: 'm1',
    ),
    const Dispositivo(
      id: 'd2',
      nombre: 'Xiaomi',
      ip: '192.168.1.14',
      tipo: TipoDispositivo.celular,
      miembroId: 'm2',
    ),
    const Dispositivo(
      id: 'd3',
      nombre: 'S20',
      ip: '192.168.1.17',
      tipo: TipoDispositivo.celular,
      miembroId: 'm3',
    ),
    const Dispositivo(
      id: 'd4',
      nombre: 'TCL-TV',
      ip: '192.168.1.10',
      tipo: TipoDispositivo.tv,
    ),
    const Dispositivo(
      id: 'd5',
      nombre: 'Impresora',
      ip: '192.168.1.22',
      tipo: TipoDispositivo.impresora,
    ),
    const Dispositivo(
      id: 'd6',
      nombre: 'Samsung-TV',
      ip: '192.168.1.25',
      tipo: TipoDispositivo.tv,
    ),
  ]);

  final ValueNotifier<String> _resumenIA = ValueNotifier<String>('');

  // Listeners para ValueListenableBuilder en las pantallas
  ValueListenable<List<Miembro>> get cambiosMiembros => _miembros;
  ValueListenable<List<Dispositivo>> get cambiosDispositivos => _dispositivos;
  ValueListenable<String> get cambiosResumenIA => _resumenIA;

  // Getters útiles (mismo estilo que ReporteService.pendientes)
  List<Miembro> get miembros => _miembros.value;
  List<Dispositivo> get dispositivos => _dispositivos.value;
  int get cantidadFuera => _miembros.value.where((m) => !m.enCasa).length;
  bool get todosEnCasa => cantidadFuera == 0;

  String nombreMiembroPorId(String? miembroId) {
    if (miembroId == null) return 'Ignorado';
    final encontrado = _miembros.value.where((m) => m.id == miembroId);
    return encontrado.isNotEmpty ? encontrado.first.nombre : 'Ignorado';
  }
  Miembro? miembroPorId(String id) {
      final encontrado = _miembros.value.where((m) => m.id == id);
      return encontrado.isNotEmpty ? encontrado.first : null;
    }

    Future<void> actualizarAvatar({
      required String miembroId,
      required String avatarId,
    }) async {
      final lista = _miembros.value.map((m) {
        if (m.id != miembroId) return m;
        return m.copyWith(avatarId: avatarId);
      }).toList();

      _miembros.value = lista;
    }

  // Publicar aviso de texto o audio desde el Modal (05)
  Future<void> publicarAviso({
    required String miembroId,
    String? texto,
    bool tieneAudio = false,
  }) async {
    final lista = _miembros.value.map((m) {
      if (m.id != miembroId) return m;
      return m.copyWith(
        aviso: texto,
        limpiarAviso: texto == null || texto.trim().isEmpty,
        tieneAudio: tieneAudio,
        ultimaActualizacion: DateTime.now(),
      );
    }).toList();

    _miembros.value = lista;
    _actualizarResumenIA();
  }

  // Útil para simular entrada/salida en la demo o al detectar Wi-Fi
  Future<void> alternarPresencia(String miembroId) async {
    final lista = _miembros.value.map((m) {
      if (m.id != miembroId) return m;
      return m.copyWith(
        enCasa: !m.enCasa,
        ultimaActualizacion: DateTime.now(),
      );
    }).toList();

    _miembros.value = lista;
    _actualizarResumenIA();
  }

  // Asignar o ignorar un dispositivo en el Panel Admin (06)
  Future<void> asignarDispositivo(String dispositivoId, String? miembroId) async {
    final lista = _dispositivos.value.map((d) {
      if (d.id != dispositivoId) return d;
      return d.copyWith(
        miembroId: miembroId,
        marcarIgnorado: miembroId == null,
      );
    }).toList();

    _dispositivos.value = lista;
  }

  // Simula el escaneo de red (luego se conectará al escáner real o Supabase)
  Future<void> escanearRed() async {
    await Future.delayed(const Duration(milliseconds: 700));
    _actualizarResumenIA();
  }

  // Luego este método llamará a tu Webhook de n8n + Gemini
  void _actualizarResumenIA() {
    final enCasa = _miembros.value.where((m) => m.enCasa).toList();
    final fuera = _miembros.value.where((m) => !m.enCasa).toList();

    if (fuera.isEmpty) {
      _resumenIA.value =
          '¡Todos están en casa! Ya pueden asegurar la puerta tranquilos.';
      return;
    }

    final nombresFuera = fuera.map((m) => m.nombre).join(' y ');
    final otrosEnCasa = enCasa.where((m) => m.id != 'm1').map((m) => m.nombre);
    final prefijo = otrosEnCasa.isNotEmpty
        ? '${otrosEnCasa.join(' y ')} ya está en casa, pero aún falta $nombresFuera.'
        : 'Aún falta $nombresFuera.';

    _resumenIA.value =
        '¡Hola Roger! $prefijo Mejor espera antes de asegurar la puerta.';
  }
}