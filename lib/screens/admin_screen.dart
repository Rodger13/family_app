import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import '../models/dispositivo.dart';
import '../services/auth_service.dart';
import '../services/hogar_service.dart';
import '../theme/app_colors.dart';
import 'package:flutter/foundation.dart';
import '../services/wifi_service.dart';

class AdminScreen extends StatefulWidget {
  const AdminScreen({super.key});

  @override
  State<AdminScreen> createState() => _AdminScreenState();
}

class _AdminScreenState extends State<AdminScreen> {
  static const _valorIgnorado = '__IGNORADO__';
  bool _escaneando = false;
  bool _guardandoWifi = false;

  Future<void> _registrarWifiActual() async {
    if (kIsWeb) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text(
            'Registra el Wi-Fi desde el celular (el navegador no permite leer el nombre de la red).',
          ),
        ),
      );
      return;
    }

    setState(() => _guardandoWifi = true);
    try {
      final ssid =
          await WifiService.instance.obtenerSsidActual(solicitarPermiso: true);
      if (!mounted) return;

      if (ssid == null) {
        final gps = await WifiService.instance.gpsActivo();
        if (!mounted) return;
        final mensaje = gps
            ? 'Conéctate al Wi-Fi de tu casa y otorga permiso de Ubicación.'
            : 'Activa la Ubicación (GPS) del celular para leer el nombre del Wi-Fi.';
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(
              mensaje,
              style: const TextStyle(color: AppColors.statusOutText),
            ),
            backgroundColor: AppColors.statusOutBg,
          ),
        );
        return;
      }

      await HogarService.instance.guardarWifiHogar(ssid);
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('Wi-Fi del hogar guardado: $ssid'),
          backgroundColor: AppColors.statusInBg,
        ),
      );
    } finally {
      if (mounted) setState(() => _guardandoWifi = false);
    }
  }

  Future<void> _copiarCodigo(String codigo) async {
    await Clipboard.setData(ClipboardData(text: codigo));
    if (!mounted) return;
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text('Código $codigo copiado al portapapeles'),
        backgroundColor: AppColors.statusInBg,
        duration: const Duration(seconds: 2),
      ),
    );
  }

  Future<void> _escanearRed() async {
    setState(() => _escaneando = true);
    await HogarService.instance.escanearRed();
    if (!mounted) return;
    setState(() => _escaneando = false);
    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(
        content: Text('Escaneo Wi-Fi completado'),
        duration: Duration(seconds: 2),
      ),
    );
  }

  IconData _iconoPorTipo(TipoDispositivo tipo) {
    switch (tipo) {
      case TipoDispositivo.celular:
        return Icons.smartphone;
      case TipoDispositivo.tv:
        return Icons.tv;
      case TipoDispositivo.impresora:
        return Icons.print_outlined;
      case TipoDispositivo.otro:
        return Icons.devices_other;
    }
  }

  @override
  Widget build(BuildContext context) {
    final codigoFamiliar =
        AuthService.instance.usuarioActual?.codigoFamiliar ?? 'FAMILY-2026';

    return Scaffold(
      body: SafeArea(
        child: Center(
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 440),
            child: Padding(
              padding: const EdgeInsets.fromLTRB(20, 16, 20, 20),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  // Barra superior
                  Row(
                    children: [
                      IconButton(
                        onPressed: () => Navigator.pop(context),
                        padding: EdgeInsets.zero,
                        constraints: const BoxConstraints(),
                        icon: const Icon(
                          Icons.arrow_back,
                          color: AppColors.textPrimary,
                          size: 24,
                        ),
                      ),
                      const SizedBox(width: 14),
                      const Text(
                        'Configuración del Hogar',
                        style: TextStyle(
                          color: AppColors.textPrimary,
                          fontSize: 20,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 24),

                  // Tarjeta Código Familiar
                  Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 18,
                      vertical: 16,
                    ),
                    decoration: BoxDecoration(
                      color: AppColors.surface,
                      borderRadius: BorderRadius.circular(16),
                      border: Border.all(color: AppColors.border),
                    ),
                    child: Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            const Text(
                              'Código Familiar',
                              style: TextStyle(
                                color: AppColors.textSecondary,
                                fontSize: 12,
                              ),
                            ),
                            const SizedBox(height: 4),
                            Text(
                              codigoFamiliar,
                              style: const TextStyle(
                                color: AppColors.primary,
                                fontSize: 22,
                                fontWeight: FontWeight.bold,
                                letterSpacing: 0.5,
                              ),
                            ),
                          ],
                        ),
                        InkWell(
                          onTap: () => _copiarCodigo(codigoFamiliar),
                          borderRadius: BorderRadius.circular(10),
                          child: Container(
                            width: 42,
                            height: 42,
                            decoration: BoxDecoration(
                              color: AppColors.background,
                              borderRadius: BorderRadius.circular(10),
                            ),
                            child: const Icon(
                              Icons.copy_rounded,
                              color: AppColors.primary,
                              size: 20,
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(height: 14),

                  // Tarjeta Wi-Fi del Hogar
                  ValueListenableBuilder<String?>(
                    valueListenable: HogarService.instance.cambiosWifiHogar,
                    builder: (context, wifiGuardado, _) {
                      final tieneWifi = wifiGuardado != null && wifiGuardado.isNotEmpty;

                      return Container(
                        padding: const EdgeInsets.symmetric(horizontal: 18, vertical: 14),
                        decoration: BoxDecoration(
                          color: AppColors.surface,
                          borderRadius: BorderRadius.circular(16),
                          border: Border.all(color: AppColors.border),
                        ),
                        child: Row(
                          children: [
                            Expanded(
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  const Text(
                                    'Wi-Fi del Hogar',
                                    style: TextStyle(
                                      color: AppColors.textSecondary,
                                      fontSize: 12,
                                    ),
                                  ),
                                  const SizedBox(height: 4),
                                  Text(
                                    tieneWifi ? wifiGuardado : 'Sin configurar',
                                    maxLines: 1,
                                    overflow: TextOverflow.ellipsis,
                                    style: TextStyle(
                                      color: tieneWifi
                                          ? AppColors.textPrimary
                                          : AppColors.textHint,
                                      fontSize: 16,
                                      fontWeight: FontWeight.w600,
                                    ),
                                  ),
                                ],
                              ),
                            ),
                            const SizedBox(width: 12),
                            OutlinedButton(
                              onPressed: _guardandoWifi ? null : _registrarWifiActual,
                              style: OutlinedButton.styleFrom(
                                foregroundColor: AppColors.primary,
                                side: const BorderSide(color: AppColors.primary),
                                padding: const EdgeInsets.symmetric(
                                  horizontal: 12,
                                  vertical: 8,
                                ),
                                shape: RoundedRectangleBorder(
                                  borderRadius: BorderRadius.circular(10),
                                ),
                              ),
                              child: _guardandoWifi
                                  ? const SizedBox(
                                      width: 16,
                                      height: 16,
                                      child: CircularProgressIndicator(
                                        strokeWidth: 2,
                                        color: AppColors.primary,
                                      ),
                                    )
                                  : Text(tieneWifi ? 'Actualizar' : 'Registrar actual'),
                            ),
                          ],
                        ),
                      );
                    },
                  ),
                  const SizedBox(height: 18),

                  // Botón Escanear Red Wi-Fi
                  ElevatedButton.icon(
                    onPressed: _escaneando ? null : _escanearRed,
                    icon: _escaneando
                        ? const SizedBox(
                            width: 18,
                            height: 18,
                            child: CircularProgressIndicator(
                              strokeWidth: 2,
                              color: AppColors.background,
                            ),
                          )
                        : const Icon(Icons.wifi, size: 20),
                    label: Text(
                      _escaneando ? 'Escaneando red...' : 'Escanear red Wi-Fi',
                    ),
                  ),
                  const SizedBox(height: 24),

                  // Lista reactiva de dispositivos
                  Expanded(
                    child: ValueListenableBuilder<List<Dispositivo>>(
                      valueListenable:
                          HogarService.instance.cambiosDispositivos,
                      builder: (context, dispositivos, _) {
                        final miembros = HogarService.instance.miembros;

                        return Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              'Dispositivos en la red (${dispositivos.length})',
                              style: const TextStyle(
                                color: AppColors.textPrimary,
                                fontSize: 15,
                                fontWeight: FontWeight.w600,
                              ),
                            ),
                            const SizedBox(height: 14),
                            Expanded(
                              child: ListView.separated(
                                itemCount: dispositivos.length,
                                separatorBuilder: (_, __) =>
                                    const SizedBox(height: 12),
                                itemBuilder: (context, index) {
                                  final disp = dispositivos[index];
                                  final ignorado = disp.esIgnorado;
                                  final etiquetaAsignada = HogarService.instance
                                      .nombreMiembroPorId(disp.miembroId);

                                  return Opacity(
                                    opacity: ignorado ? 0.6 : 1.0,
                                    child: Container(
                                      padding: const EdgeInsets.symmetric(
                                        horizontal: 16,
                                        vertical: 14,
                                      ),
                                      decoration: BoxDecoration(
                                        color: AppColors.surface,
                                        borderRadius: BorderRadius.circular(14),
                                        border: Border.all(
                                          color: AppColors.border,
                                        ),
                                      ),
                                      child: Row(
                                        children: [
                                          Icon(
                                            _iconoPorTipo(disp.tipo),
                                            color: ignorado
                                                ? AppColors.textHint
                                                : AppColors.primary,
                                            size: 24,
                                          ),
                                          const SizedBox(width: 14),
                                          Expanded(
                                            child: Column(
                                              crossAxisAlignment:
                                                  CrossAxisAlignment.start,
                                              children: [
                                                Text(
                                                  disp.nombre,
                                                  style: const TextStyle(
                                                    color:
                                                        AppColors.textPrimary,
                                                    fontSize: 14,
                                                    fontWeight: FontWeight.w600,
                                                  ),
                                                ),
                                                const SizedBox(height: 2),
                                                Text(
                                                  disp.ip,
                                                  style: const TextStyle(
                                                    color: AppColors.textHint,
                                                    fontSize: 12,
                                                  ),
                                                ),
                                              ],
                                            ),
                                          ),

                                          // Selector de asignación
                                          PopupMenuButton<String>(
                                            color: AppColors.surface,
                                            onSelected: (valor) {
                                              final nuevoId =
                                                  valor == _valorIgnorado
                                                      ? null
                                                      : valor;
                                              HogarService.instance
                                                  .asignarDispositivo(
                                                disp.id,
                                                nuevoId,
                                              );
                                            },
                                            itemBuilder: (_) => [
                                              ...miembros.map(
                                                (m) => PopupMenuItem<String>(
                                                  value: m.id,
                                                  child: Text(m.nombre),
                                                ),
                                              ),
                                              const PopupMenuDivider(),
                                              const PopupMenuItem<String>(
                                                value: _valorIgnorado,
                                                child: Text(
                                                  'Ignorado',
                                                  style: TextStyle(
                                                    color: AppColors.textHint,
                                                  ),
                                                ),
                                              ),
                                            ],
                                            child: Container(
                                              padding:
                                                  const EdgeInsets.symmetric(
                                                horizontal: 12,
                                                vertical: 6,
                                              ),
                                              decoration: BoxDecoration(
                                                color: AppColors.background,
                                                borderRadius:
                                                    BorderRadius.circular(8),
                                                border: Border.all(
                                                  color: ignorado
                                                      ? AppColors.border
                                                      : AppColors.primary,
                                                ),
                                              ),
                                              child: Row(
                                                mainAxisSize: MainAxisSize.min,
                                                children: [
                                                  Text(
                                                    etiquetaAsignada,
                                                    style: TextStyle(
                                                      color: ignorado
                                                          ? AppColors.textHint
                                                          : AppColors.primary,
                                                      fontSize: 12,
                                                      fontWeight:
                                                          FontWeight.w500,
                                                    ),
                                                  ),
                                                  const SizedBox(width: 4),
                                                  Icon(
                                                    Icons.arrow_drop_down,
                                                    size: 16,
                                                    color: ignorado
                                                        ? AppColors.textHint
                                                        : AppColors.primary,
                                                  ),
                                                ],
                                              ),
                                            ),
                                          ),
                                        ],
                                      ),
                                    ),
                                  );
                                },
                              ),
                            ),
                            const SizedBox(height: 12),
                            const Center(
                              child: Text(
                                'Los cambios se guardan automáticamente',
                                style: TextStyle(
                                  color: AppColors.textHint,
                                  fontSize: 12,
                                ),
                              ),
                            ),
                          ],
                        );
                      },
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}