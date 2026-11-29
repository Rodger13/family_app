import 'package:flutter/material.dart';
import '../models/miembro.dart';
import '../services/audio_service.dart';
import '../services/auth_service.dart';
import '../services/hogar_service.dart';
import '../services/wifi_service.dart';
import '../theme/app_colors.dart';
import '../utils/mensajes_app.dart';
import '../widgets/avatar_miembro.dart';
import '../widgets/aviso_modal.dart';
import '../widgets/miembro_card.dart';
import '../widgets/perfil_modal.dart';
import '../widgets/texto_maquina_escribir.dart';
import 'admin_screen.dart';

class DashboardScreen extends StatefulWidget {
  const DashboardScreen({super.key});

  @override
  State<DashboardScreen> createState() => _DashboardScreenState();
}

class _DashboardScreenState extends State<DashboardScreen>
    with WidgetsBindingObserver {
  bool _escaneando = false;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addObserver(this);
  }

  @override
  void dispose() {
    WidgetsBinding.instance.removeObserver(this);
    super.dispose();
  }

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    if (state == AppLifecycleState.resumed) {
      WifiService.instance.verificarAhora(solicitarPermiso: false);
    }
  }

  Future<void> _refrescarRed() async {
    setState(() => _escaneando = true);
    try {
      await HogarService.instance.escanearRed();
      if (!mounted) return;
      MensajesApp.info(context, 'Estado del hogar actualizado.');
    } catch (e) {
      if (!mounted) return;
      MensajesApp.error(context, e);
    } finally {
      if (mounted) setState(() => _escaneando = false);
    }
  }

  void _alTocarMiembro(Miembro miembro, String usuarioActualId) {
    if (miembro.id == usuarioActualId) {
      AvisoModal.mostrar(context, miembro);
      return;
    }

    if (!miembro.tieneAviso) {
      MensajesApp.info(
        context,
        '${miembro.nombre} no dejó avisos. Mantén presionado para simular llegada/salida.',
      );
      return;
    }

    showDialog(
      context: context,
      builder: (_) => AlertDialog(
        backgroundColor: AppColors.surface,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
        title: Text('Aviso de ${miembro.nombre}'),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            if (miembro.aviso != null && miembro.aviso!.isNotEmpty)
              Text(
                miembro.aviso!,
                style: const TextStyle(
                  color: AppColors.textLabel,
                  fontSize: 15,
                ),
              ),
            if (miembro.tieneAudio &&
                miembro.audioUrl != null &&
                miembro.audioUrl!.trim().isNotEmpty) ...[
              if (miembro.aviso != null && miembro.aviso!.trim().isNotEmpty)
                const SizedBox(height: 14),
              ValueListenableBuilder<String?>(
                valueListenable: AudioService.instance.cambiosReproduciendoId,
                builder: (context, reproduciendoId, _) {
                  final sonando = reproduciendoId == miembro.id;

                  return OutlinedButton.icon(
                    onPressed: () async {
                      try {
                        await AudioService.instance.alternarReproduccion(
                          miembroId: miembro.id,
                          audioUrl: miembro.audioUrl!.trim(),
                        );
                      } catch (_) {
                        if (!context.mounted) return;
                        MensajesApp.error(
                          context,
                          'No se pudo reproducir la nota de voz.',
                        );
                      }
                    },
                    icon: Icon(
                      sonando ? Icons.stop_rounded : Icons.play_arrow_rounded,
                      size: 20,
                    ),
                    label: Text(
                      sonando
                          ? 'Detener nota de voz'
                          : 'Reproducir nota de voz',
                    ),
                    style: OutlinedButton.styleFrom(
                      foregroundColor:
                          sonando ? AppColors.background : AppColors.primary,
                      backgroundColor:
                          sonando ? AppColors.primary : AppColors.background,
                      side: const BorderSide(color: AppColors.primary),
                      minimumSize: const Size(double.infinity, 42),
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(10),
                      ),
                    ),
                  );
                },
              ),
            ],
          ],
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('Cerrar'),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final usuario = AuthService.instance.usuarioActual;
    final nombreUsuario = usuario?.nombre ?? 'Roger';
    final nombreHogar = usuario?.nombreHogar ?? 'Casa Familia Paco';
    final esAdmin = usuario?.esAdmin ?? true;
    final usuarioId = usuario?.id ?? 'm1';

    return Scaffold(
      body: SafeArea(
        child: Center(
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 440),
            child: Padding(
              padding: const EdgeInsets.fromLTRB(20, 20, 20, 20),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  // Encabezado
                  Row(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              'Hola, $nombreUsuario',
                              style: const TextStyle(
                                color: AppColors.textPrimary,
                                fontSize: 26,
                                fontWeight: FontWeight.bold,
                              ),
                            ),
                            const SizedBox(height: 2),
                            Text(
                              nombreHogar,
                              style: const TextStyle(
                                color: AppColors.textSecondary,
                                fontSize: 14,
                              ),
                            ),
                          ],
                        ),
                      ),
                      IconButton(
                        tooltip: 'Actualizar estado',
                        onPressed: _escaneando ? null : _refrescarRed,
                        icon: _escaneando
                            ? const SizedBox(
                                width: 20,
                                height: 20,
                                child: CircularProgressIndicator(
                                  strokeWidth: 2,
                                  color: AppColors.primary,
                                ),
                              )
                            : const Icon(
                                Icons.sync,
                                color: AppColors.primary,
                                size: 26,
                              ),
                      ),
                      if (esAdmin)
                        IconButton(
                          tooltip: 'Configuración del Hogar',
                          onPressed: () {
                            Navigator.push(
                              context,
                              MaterialPageRoute(
                                builder: (_) => const AdminScreen(),
                              ),
                            );
                          },
                          icon: const Icon(
                            Icons.settings,
                            color: AppColors.textSecondary,
                            size: 26,
                          ),
                        ),
                      const SizedBox(width: 4),
                      ValueListenableBuilder<List<Miembro>>(
                        valueListenable: HogarService.instance.cambiosMiembros,
                        builder: (context, _, __) {
                          final actual =
                              HogarService.instance.miembroPorId(usuarioId);
                          return InkWell(
                            onTap: () => PerfilModal.mostrar(context),
                            borderRadius: BorderRadius.circular(99),
                            child: Container(
                              padding: const EdgeInsets.all(2),
                              decoration: BoxDecoration(
                                shape: BoxShape.circle,
                                border: Border.all(
                                  color: AppColors.border,
                                  width: 1.5,
                                ),
                              ),
                              child: AvatarMiembro(
                                avatarId: actual?.avatarId ?? 'persona',
                                avatarUrl: actual?.avatarUrl,
                                tamano: 32,
                              ),
                            ),
                          );
                        },
                      ),
                    ],
                  ),
                  const SizedBox(height: 20),

                  // Tarjeta Asistente IA
                  ValueListenableBuilder<String>(
                    valueListenable: HogarService.instance.cambiosResumenIA,
                    builder: (context, resumen, _) {
                      return ValueListenableBuilder<bool>(
                        valueListenable:
                            HogarService.instance.cambiosCargandoIA,
                        builder: (context, cargandoIA, _) {
                          return Container(
                            width: double.infinity,
                            padding: const EdgeInsets.all(16),
                            decoration: BoxDecoration(
                              color: AppColors.surface,
                              borderRadius: BorderRadius.circular(16),
                              border: Border.all(
                                color:
                                    AppColors.primary.withValues(alpha: 0.35),
                              ),
                            ),
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Row(
                                  children: [
                                    const Icon(
                                      Icons.auto_awesome,
                                      color: AppColors.primary,
                                      size: 18,
                                    ),
                                    const SizedBox(width: 8),
                                    const Expanded(
                                      child: Text(
                                        'Asistente IA',
                                        style: TextStyle(
                                          color: AppColors.primary,
                                          fontSize: 14,
                                          fontWeight: FontWeight.w600,
                                        ),
                                      ),
                                    ),
                                    SizedBox(
                                      width: 28,
                                      height: 28,
                                      child: Center(
                                        child: cargandoIA
                                            ? const SizedBox(
                                                width: 16,
                                                height: 16,
                                                child:
                                                    CircularProgressIndicator(
                                                  strokeWidth: 2,
                                                  color: AppColors.primary,
                                                ),
                                              )
                                            : IconButton(
                                                onPressed: () {
                                                  HogarService.instance
                                                      .regenerarResumenIA();
                                                },
                                                padding: EdgeInsets.zero,
                                                constraints:
                                                    const BoxConstraints(),
                                                tooltip:
                                                    'Actualizar resumen IA',
                                                icon: const Icon(
                                                  Icons.refresh_rounded,
                                                  color:
                                                      AppColors.textSecondary,
                                                  size: 18,
                                                ),
                                              ),
                                      ),
                                    ),
                                  ],
                                ),
                                const SizedBox(height: 10),
                                AnimatedOpacity(
                                  duration: const Duration(milliseconds: 200),
                                  opacity: cargandoIA ? 0.55 : 1.0,
                                  child: TextoMaquinaEscribir(
                                    texto: resumen,
                                    animar: resumen !=
                                        'Cargando estado del hogar...',
                                    velocidad: const Duration(milliseconds: 22),
                                    style: const TextStyle(
                                      color: AppColors.textLabel,
                                      fontSize: 14,
                                      height: 1.4,
                                    ),
                                  ),
                                ),
                              ],
                            ),
                          );
                        },
                      );
                    },
                  ),
                  const SizedBox(height: 24),

                  const Text(
                    'Miembros del hogar',
                    style: TextStyle(
                      color: AppColors.textPrimary,
                      fontSize: 16,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                  const SizedBox(height: 14),

                  // Cuadrícula de miembros + Barra de puerta reactivos
                  Expanded(
                    child: ValueListenableBuilder<List<Miembro>>(
                      valueListenable: HogarService.instance.cambiosMiembros,
                      builder: (context, miembros, _) {
                        final faltan = miembros.where((m) => !m.enCasa).length;
                        final todosEnCasa = faltan == 0;

                        return Column(
                          children: [
                            Expanded(
                              child: GridView.builder(
                                itemCount: miembros.length,
                                gridDelegate:
                                    const SliverGridDelegateWithFixedCrossAxisCount(
                                  crossAxisCount: 2,
                                  crossAxisSpacing: 14,
                                  mainAxisSpacing: 14,
                                  childAspectRatio: 0.92,
                                ),
                                itemBuilder: (context, index) {
                                  final miembro = miembros[index];
                                  return MiembroCard(
                                    miembro: miembro,
                                    onTap: () =>
                                        _alTocarMiembro(miembro, usuarioId),
                                    onLongPress: () => HogarService.instance
                                        .alternarPresencia(miembro.id),
                                  );
                                },
                              ),
                            ),
                            const SizedBox(height: 16),

                            // Indicador de puerta inferior
                            Container(
                              width: double.infinity,
                              padding: const EdgeInsets.symmetric(
                                horizontal: 18,
                                vertical: 15,
                              ),
                              decoration: BoxDecoration(
                                color: AppColors.surface,
                                borderRadius: BorderRadius.circular(14),
                                border: Border.all(
                                  color: todosEnCasa
                                      ? AppColors.statusInBorder
                                      : AppColors.statusOutBorder,
                                  width: 1.2,
                                ),
                              ),
                              child: Row(
                                mainAxisAlignment:
                                    MainAxisAlignment.spaceBetween,
                                children: [
                                  Expanded(
                                    child: Text(
                                      todosEnCasa
                                          ? 'Todos en casa · Puedes asegurar la puerta'
                                          : (faltan == 1
                                              ? 'Falta 1 persona · No asegurar la puerta'
                                              : 'Faltan $faltan personas · No asegurar la puerta'),
                                      style: const TextStyle(
                                        color: AppColors.textPrimary,
                                        fontSize: 13.5,
                                        fontWeight: FontWeight.w500,
                                      ),
                                    ),
                                  ),
                                  const SizedBox(width: 10),
                                  Icon(
                                    todosEnCasa
                                        ? Icons.lock_rounded
                                        : Icons.lock_open_rounded,
                                    color: todosEnCasa
                                        ? AppColors.statusInBorder
                                        : AppColors.statusOutBorder,
                                    size: 22,
                                  ),
                                ],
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