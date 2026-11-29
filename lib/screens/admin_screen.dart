import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import '../models/miembro.dart';
import '../services/auth_service.dart';
import '../services/hogar_service.dart';
import '../services/wifi_service.dart';
import '../theme/app_colors.dart';

class AdminScreen extends StatefulWidget {
  const AdminScreen({super.key});

  @override
  State<AdminScreen> createState() => _AdminScreenState();
}

class _AdminScreenState extends State<AdminScreen> {
  bool _guardandoWifi = false;

  Future<void> _copiarCodigo(String codigo) async {
    await Clipboard.setData(ClipboardData(text: codigo));
    if (!mounted) return;
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text('Código copiado: $codigo'),
        backgroundColor: AppColors.statusInBg,
      ),
    );
  }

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

  Future<void> _alternarRol(Miembro miembro) async {
    final nuevoRol = miembro.esAdmin ? 'usuario' : 'admin';
    try {
      await HogarService.instance.cambiarRolMiembro(
        miembroId: miembro.id,
        nuevoRol: nuevoRol,
      );
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(
            nuevoRol == 'admin'
                ? '${miembro.nombre} ahora es Administrador.'
                : '${miembro.nombre} ahora es Usuario.',
          ),
          backgroundColor: AppColors.statusInBg,
        ),
      );
    } catch (e) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(
            'No se pudo actualizar el rol: $e',
            style: const TextStyle(color: AppColors.statusOutText),
          ),
          backgroundColor: AppColors.statusOutBg,
        ),
      );
    }
  }

  Future<void> _confirmarEliminarMiembro(Miembro miembro) async {
    final confirmar = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        backgroundColor: AppColors.surface,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(18),
          side: const BorderSide(color: AppColors.border),
        ),
        title: const Text(
          'Quitar del hogar',
          style: TextStyle(color: AppColors.textPrimary),
        ),
        content: Text(
          '¿Seguro que quieres quitar a ${miembro.nombre} de este hogar?',
          style: const TextStyle(color: AppColors.textSecondary),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context, false),
            child: const Text(
              'Cancelar',
              style: TextStyle(color: AppColors.textSecondary),
            ),
          ),
          ElevatedButton(
            onPressed: () => Navigator.pop(context, true),
            style: ElevatedButton.styleFrom(
              backgroundColor: AppColors.statusOutBg,
              foregroundColor: AppColors.statusOutText,
            ),
            child: const Text('Quitar'),
          ),
        ],
      ),
    );

    if (confirmar != true) return;

    try {
      await HogarService.instance.eliminarMiembro(miembro.id);
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('${miembro.nombre} fue retirado del hogar.'),
          backgroundColor: AppColors.statusInBg,
        ),
      );
    } catch (e) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(
            'No se pudo quitar al miembro: $e',
            style: const TextStyle(color: AppColors.statusOutText),
          ),
          backgroundColor: AppColors.statusOutBg,
        ),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    final usuario = AuthService.instance.usuarioActual;
    final codigoFamiliar = usuario?.codigoFamiliar ?? 'SIN-CODIGO';
    final nombreHogar = usuario?.nombreHogar ?? 'Mi Hogar';

    return Scaffold(
      appBar: AppBar(
        title: const Text('Configuración del Hogar'),
        centerTitle: false,
      ),
      body: SafeArea(
        child: ListView(
          padding: const EdgeInsets.all(20),
          children: [
            // Tarjeta Código Familiar
            Container(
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
                        Text(
                          'Código Familiar • $nombreHogar',
                          style: const TextStyle(
                            color: AppColors.textSecondary,
                            fontSize: 12,
                          ),
                        ),
                        const SizedBox(height: 4),
                        Text(
                          codigoFamiliar,
                          style: const TextStyle(
                            color: AppColors.primary,
                            fontSize: 20,
                            fontWeight: FontWeight.bold,
                            letterSpacing: 1.2,
                          ),
                        ),
                      ],
                    ),
                  ),
                  IconButton(
                    tooltip: 'Copiar código',
                    onPressed: () => _copiarCodigo(codigoFamiliar),
                    icon: const Icon(Icons.copy_rounded, color: AppColors.primary),
                  ),
                ],
              ),
            ),

            const SizedBox(height: 14),

            // Tarjeta Wi-Fi del Hogar
            ValueListenableBuilder<String?>(
              valueListenable: HogarService.instance.cambiosWifiHogar,
              builder: (context, wifiGuardado, _) {
                final tieneWifi =
                    wifiGuardado != null && wifiGuardado.isNotEmpty;

                return Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 18,
                    vertical: 14,
                  ),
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

            const SizedBox(height: 24),

            // Lista de Miembros del Hogar
            ValueListenableBuilder<List<Miembro>>(
              valueListenable: HogarService.instance.cambiosMiembros,
              builder: (context, miembros, _) {
                return Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        const Text(
                          'Miembros del hogar',
                          style: TextStyle(
                            color: AppColors.textPrimary,
                            fontSize: 16,
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                        Text(
                          '${miembros.length} ${miembros.length == 1 ? 'miembro' : 'miembros'}',
                          style: const TextStyle(
                            color: AppColors.textSecondary,
                            fontSize: 13,
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 12),
                    if (miembros.isEmpty)
                      Container(
                        width: double.infinity,
                        padding: const EdgeInsets.all(20),
                        decoration: BoxDecoration(
                          color: AppColors.surface,
                          borderRadius: BorderRadius.circular(16),
                          border: Border.all(color: AppColors.border),
                        ),
                        child: const Text(
                          'Aún no hay miembros registrados. Comparte el código familiar para que se unan.',
                          style: TextStyle(color: AppColors.textSecondary),
                        ),
                      )
                    else
                      ...miembros.map((miembro) {
                        final esUsuarioActual = miembro.id == usuario?.id;
                        final inicial = miembro.nombre.isNotEmpty
                            ? miembro.nombre[0].toUpperCase()
                            : '?';

                        return Container(
                          margin: const EdgeInsets.only(bottom: 10),
                          padding: const EdgeInsets.symmetric(
                            horizontal: 14,
                            vertical: 12,
                          ),
                          decoration: BoxDecoration(
                            color: AppColors.surface,
                            borderRadius: BorderRadius.circular(14),
                            border: Border.all(color: AppColors.border),
                          ),
                          child: Row(
                            children: [
                              Stack(
                                children: [
                                  CircleAvatar(
                                    radius: 22,
                                    backgroundColor:
                                        AppColors.primary.withValues(alpha: 0.15),
                                    child: Text(
                                      inicial,
                                      style: const TextStyle(
                                        color: AppColors.primary,
                                        fontWeight: FontWeight.bold,
                                        fontSize: 16,
                                      ),
                                    ),
                                  ),
                                  Positioned(
                                    right: 0,
                                    bottom: 0,
                                    child: Container(
                                      width: 12,
                                      height: 12,
                                      decoration: BoxDecoration(
                                        color: miembro.enCasa
                                            ? const Color(0xFF4ADE80)
                                            : AppColors.statusOutText,
                                        shape: BoxShape.circle,
                                        border: Border.all(
                                          color: AppColors.surface,
                                          width: 2,
                                        ),
                                      ),
                                    ),
                                  ),
                                ],
                              ),
                              const SizedBox(width: 12),
                              Expanded(
                                child: Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    Row(
                                      children: [
                                        Flexible(
                                          child: Text(
                                            esUsuarioActual
                                                ? '${miembro.nombre} (Tú)'
                                                : miembro.nombre,
                                            overflow: TextOverflow.ellipsis,
                                            style: const TextStyle(
                                              color: AppColors.textPrimary,
                                              fontWeight: FontWeight.w600,
                                              fontSize: 15,
                                            ),
                                          ),
                                        ),
                                        const SizedBox(width: 8),
                                        Container(
                                          padding: const EdgeInsets.symmetric(
                                            horizontal: 8,
                                            vertical: 2,
                                          ),
                                          decoration: BoxDecoration(
                                            color: miembro.esAdmin
                                                ? AppColors.primary
                                                    .withValues(alpha: 0.18)
                                                : AppColors.border,
                                            borderRadius:
                                                BorderRadius.circular(20),
                                          ),
                                          child: Text(
                                            miembro.esAdmin
                                                ? 'Admin'
                                                : 'Usuario',
                                            style: TextStyle(
                                              color: miembro.esAdmin
                                                  ? AppColors.primary
                                                  : AppColors.textSecondary,
                                              fontSize: 11,
                                              fontWeight: FontWeight.w600,
                                            ),
                                          ),
                                        ),
                                      ],
                                    ),
                                    const SizedBox(height: 3),
                                    Text(
                                      miembro.correo.isNotEmpty
                                          ? '${miembro.correo} • ${miembro.enCasa ? 'En casa' : 'Fuera'}'
                                          : (miembro.enCasa
                                              ? 'En casa'
                                              : 'Fuera'),
                                      maxLines: 1,
                                      overflow: TextOverflow.ellipsis,
                                      style: const TextStyle(
                                        color: AppColors.textSecondary,
                                        fontSize: 12,
                                      ),
                                    ),
                                  ],
                                ),
                              ),
                              if (!esUsuarioActual)
                                PopupMenuButton<String>(
                                  icon: const Icon(
                                    Icons.more_vert,
                                    color: AppColors.textSecondary,
                                  ),
                                  color: AppColors.surface,
                                  onSelected: (opcion) {
                                    if (opcion == 'rol') {
                                      _alternarRol(miembro);
                                    } else if (opcion == 'eliminar') {
                                      _confirmarEliminarMiembro(miembro);
                                    }
                                  },
                                  itemBuilder: (_) => [
                                    PopupMenuItem(
                                      value: 'rol',
                                      child: Text(
                                        miembro.esAdmin
                                            ? 'Cambiar a Usuario'
                                            : 'Hacer Administrador',
                                        style: const TextStyle(
                                          color: AppColors.textPrimary,
                                        ),
                                      ),
                                    ),
                                    const PopupMenuItem(
                                      value: 'eliminar',
                                      child: Text(
                                        'Quitar del hogar',
                                        style: TextStyle(
                                          color: AppColors.statusOutText,
                                        ),
                                      ),
                                    ),
                                  ],
                                ),
                            ],
                          ),
                        );
                      }),
                  ],
                );
              },
            ),
          ],
        ),
      ),
    );
  }
}