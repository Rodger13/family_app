import 'dart:async';
import 'package:connectivity_plus/connectivity_plus.dart';
import 'package:flutter/foundation.dart';
import 'package:network_info_plus/network_info_plus.dart';
import 'package:permission_handler/permission_handler.dart';

class WifiService {
  WifiService._();
  static final WifiService instance = WifiService._();

  final Connectivity _connectivity = Connectivity();
  final NetworkInfo _networkInfo = NetworkInfo();

  StreamSubscription<List<ConnectivityResult>>? _subConectividad;
  String? Function()? _obtenerWifiHogar;
  Future<void> Function(bool enCasa)? _onCambioPresencia;

  String? _limpiarSsid(String? raw) {
    if (raw == null) return null;
    final limpio = raw.replaceAll('"', '').trim();
    if (limpio.isEmpty || limpio.toLowerCase() == '<unknown ssid>') {
      return null;
    }
    return limpio;
  }

  Future<bool> _asegurarPermisoUbicacion({required bool solicitar}) async {
    if (kIsWeb) return false;

    var estado = await Permission.locationWhenInUse.status;
    if (!estado.isGranted && solicitar) {
      estado = await Permission.locationWhenInUse.request();
    }
    return estado.isGranted;
  }

  /// Devuelve el nombre (SSID) de la red Wi-Fi actual o null si no está en Wi-Fi / sin permiso.
  Future<String?> obtenerSsidActual({bool solicitarPermiso = true}) async {
    if (kIsWeb) return null;

    final resultados = await _connectivity.checkConnectivity();
    if (!resultados.contains(ConnectivityResult.wifi)) return null;

    final tienePermiso =
        await _asegurarPermisoUbicacion(solicitar: solicitarPermiso);
    if (!tienePermiso) return null;

    final ssidRaw = await _networkInfo.getWifiName();
    return _limpiarSsid(ssidRaw);
  }

  Future<bool> gpsActivo() async {
    if (kIsWeb) return false;
    return Permission.locationWhenInUse.serviceStatus.isEnabled;
  }

  Future<void> iniciarMonitoreo({
    required String? Function() obtenerWifiHogar,
    required Future<void> Function(bool enCasa) onCambioPresencia,
  }) async {
    await detenerMonitoreo();
    if (kIsWeb) return;

    _obtenerWifiHogar = obtenerWifiHogar;
    _onCambioPresencia = onCambioPresencia;

    // Primera verificación al iniciar sesión o abrir la app
    await verificarAhora(solicitarPermiso: true);

    // Escucha en vivo cambios entre Wi-Fi y datos móviles
    _subConectividad = _connectivity.onConnectivityChanged.listen((_) async {
      // Pequeña pausa para que Android termine de negociar el SSID al reconectar
      await Future.delayed(const Duration(milliseconds: 900));
      await verificarAhora(solicitarPermiso: false);
    });
  }

  Future<void> verificarAhora({bool solicitarPermiso = false}) async {
    if (kIsWeb) return;

    final wifiHogar = _obtenerWifiHogar?.call();
    final onCambio = _onCambioPresencia;
    if (wifiHogar == null || wifiHogar.trim().isEmpty || onCambio == null) {
      return;
    }

    final resultados = await _connectivity.checkConnectivity();
    final conectadoAWifi = resultados.contains(ConnectivityResult.wifi);

    // Si pasó a datos móviles o apagó el Wi-Fi, está fuera del router del hogar
    if (!conectadoAWifi) {
      await onCambio(false);
      return;
    }

    final ssidActual =
        await obtenerSsidActual(solicitarPermiso: solicitarPermiso);
    if (ssidActual == null) return;

    final estaEnCasa =
        ssidActual.toLowerCase() == wifiHogar.trim().toLowerCase();
    await onCambio(estaEnCasa);
  }

  Future<void> detenerMonitoreo() async {
    await _subConectividad?.cancel();
    _subConectividad = null;
    _obtenerWifiHogar = null;
    _onCambioPresencia = null;
  }
}