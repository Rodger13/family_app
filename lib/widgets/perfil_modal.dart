import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:image_picker/image_picker.dart';
import '../models/miembro.dart';
import '../screens/login_screen.dart';
import '../services/auth_service.dart';
import '../services/hogar_service.dart';
import '../theme/app_colors.dart';
import 'avatar_miembro.dart';

class PerfilModal extends StatefulWidget {
  const PerfilModal({super.key});

  static Future<void> mostrar(BuildContext context) {
    return showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: AppColors.surface,
      barrierColor: Colors.black.withValues(alpha: 0.65),
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
      ),
      builder: (_) => const PerfilModal(),
    );
  }

  @override
  State<PerfilModal> createState() => _PerfilModalState();
}

class _PerfilModalState extends State<PerfilModal> {
  final ImagePicker _picker = ImagePicker();
  bool _subiendoFoto = false;

  void _cerrarSesion() {
    AuthService.instance.cerrarSesion();
    Navigator.of(context).pushAndRemoveUntil(
      MaterialPageRoute(builder: (_) => const LoginScreen()),
      (route) => false,
    );
  }

  String _obtenerExtension(XFile archivo) {
    final mime = archivo.mimeType?.toLowerCase();
    if (mime == 'image/png') return 'png';
    if (mime == 'image/webp') return 'webp';

    final nombre = archivo.name.toLowerCase();
    if (nombre.endsWith('.png')) return 'png';
    if (nombre.endsWith('.webp')) return 'webp';
    return 'jpg';
  }

  Future<void> _seleccionarYSubirFoto(ImageSource fuente) async {
    final usuarioId = AuthService.instance.usuarioActual?.id;
    if (usuarioId == null || _subiendoFoto) return;

    try {
      final archivo = await _picker.pickImage(
        source: fuente,
        maxWidth: 512,
        maxHeight: 512,
        imageQuality: 80,
      );
      if (archivo == null) return;

      setState(() => _subiendoFoto = true);

      final bytes = await archivo.readAsBytes();
      final extension = _obtenerExtension(archivo);

      await HogarService.instance.subirFotoPerfil(
        miembroId: usuarioId,
        bytes: bytes,
        extension: extension,
      );

      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Foto de perfil actualizada.'),
          backgroundColor: AppColors.statusInBg,
        ),
      );
    } catch (e) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(
            'No se pudo subir la foto: $e',
            style: const TextStyle(color: AppColors.statusOutText),
          ),
          backgroundColor: AppColors.statusOutBg,
        ),
      );
    } finally {
      if (mounted) setState(() => _subiendoFoto = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final usuario = AuthService.instance.usuarioActual;
    final usuarioId = usuario?.id ?? 'm1';
    final nombre = usuario?.nombre ?? 'Roger';
    final correo = usuario?.correo ?? 'roger@test.com';
    final rolTexto = (usuario?.esAdmin ?? true) ? 'Administrador' : 'Usuario';

    return Padding(
      padding: const EdgeInsets.fromLTRB(20, 12, 20, 28),
      child: Center(
        heightFactor: 1,
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 420),
          child: ValueListenableBuilder<List<Miembro>>(
            valueListenable: HogarService.instance.cambiosMiembros,
            builder: (context, _, __) {
              final miembroActual =
                  HogarService.instance.miembroPorId(usuarioId);
              final avatarActual = miembroActual?.avatarId ?? 'persona';
              final avatarUrlActual = miembroActual?.avatarUrl;
              final tieneFotoReal =
                  avatarUrlActual != null && avatarUrlActual.isNotEmpty;

              return Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  // Manija superior
                  Center(
                    child: Container(
                      width: 40,
                      height: 4,
                      decoration: BoxDecoration(
                        color: const Color(0xFF475569),
                        borderRadius: BorderRadius.circular(99),
                      ),
                    ),
                  ),
                  const SizedBox(height: 20),

                  // Datos de cuenta
                  Row(
                    children: [
                      Stack(
                        alignment: Alignment.center,
                        children: [
                          AvatarMiembro(
                            avatarId: avatarActual,
                            avatarUrl: avatarUrlActual,
                            tamano: 54,
                          ),
                          if (_subiendoFoto)
                            Container(
                              width: 54,
                              height: 54,
                              decoration: BoxDecoration(
                                color: Colors.black.withValues(alpha: 0.55),
                                shape: BoxShape.circle,
                              ),
                              child: const Padding(
                                padding: EdgeInsets.all(14),
                                child: CircularProgressIndicator(
                                  strokeWidth: 2.5,
                                  color: AppColors.primary,
                                ),
                              ),
                            ),
                        ],
                      ),
                      const SizedBox(width: 14),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              nombre,
                              style: const TextStyle(
                                color: AppColors.textPrimary,
                                fontSize: 18,
                                fontWeight: FontWeight.bold,
                              ),
                            ),
                            const SizedBox(height: 2),
                            Text(
                              correo,
                              style: const TextStyle(
                                color: AppColors.textSecondary,
                                fontSize: 13,
                              ),
                            ),
                          ],
                        ),
                      ),
                      Container(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 10,
                          vertical: 4,
                        ),
                        decoration: BoxDecoration(
                          color: AppColors.background,
                          borderRadius: BorderRadius.circular(99),
                          border: Border.all(color: AppColors.border),
                        ),
                        child: Text(
                          rolTexto,
                          style: const TextStyle(
                            color: AppColors.primary,
                            fontSize: 11,
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 20),

                  // Botones para foto real
                  const Text(
                    'Foto de perfil',
                    style: TextStyle(
                      color: AppColors.textLabel,
                      fontSize: 14,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                  const SizedBox(height: 10),
                  if (kIsWeb)
                    OutlinedButton.icon(
                      onPressed: _subiendoFoto
                          ? null
                          : () => _seleccionarYSubirFoto(ImageSource.gallery),
                      icon: const Icon(Icons.photo_library_rounded, size: 18),
                      label: Text(
                        _subiendoFoto ? 'Subiendo foto...' : 'Subir foto',
                      ),
                      style: OutlinedButton.styleFrom(
                        foregroundColor: AppColors.primary,
                        side: const BorderSide(color: AppColors.primary),
                        minimumSize: const Size(double.infinity, 44),
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(12),
                        ),
                      ),
                    )
                  else
                    Row(
                      children: [
                        Expanded(
                          child: OutlinedButton.icon(
                            onPressed: _subiendoFoto
                                ? null
                                : () =>
                                    _seleccionarYSubirFoto(ImageSource.gallery),
                            icon: const Icon(
                              Icons.photo_library_rounded,
                              size: 18,
                            ),
                            label: const Text('Galería'),
                            style: OutlinedButton.styleFrom(
                              foregroundColor: AppColors.primary,
                              side: const BorderSide(color: AppColors.primary),
                              minimumSize: const Size(0, 44),
                              shape: RoundedRectangleBorder(
                                borderRadius: BorderRadius.circular(12),
                              ),
                            ),
                          ),
                        ),
                        const SizedBox(width: 10),
                        Expanded(
                          child: OutlinedButton.icon(
                            onPressed: _subiendoFoto
                                ? null
                                : () =>
                                    _seleccionarYSubirFoto(ImageSource.camera),
                            icon: const Icon(
                              Icons.camera_alt_rounded,
                              size: 18,
                            ),
                            label: const Text('Cámara'),
                            style: OutlinedButton.styleFrom(
                              foregroundColor: AppColors.primary,
                              side: const BorderSide(color: AppColors.primary),
                              minimumSize: const Size(0, 44),
                              shape: RoundedRectangleBorder(
                                borderRadius: BorderRadius.circular(12),
                              ),
                            ),
                          ),
                        ),
                      ],
                    ),

                  const SizedBox(height: 20),

                  const Text(
                    'O elige un avatar',
                    style: TextStyle(
                      color: AppColors.textLabel,
                      fontSize: 14,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                  const SizedBox(height: 14),

                  // Selector de avatares predefinidos
                  Wrap(
                    spacing: 12,
                    runSpacing: 12,
                    children: AvatarCatalogo.opciones.map((opcion) {
                      final seleccionado =
                          !tieneFotoReal && opcion.id == avatarActual;

                      return GestureDetector(
                        onTap: _subiendoFoto
                            ? null
                            : () {
                                HogarService.instance.actualizarAvatar(
                                  miembroId: usuarioId,
                                  avatarId: opcion.id,
                                );
                              },
                        child: AnimatedContainer(
                          duration: const Duration(milliseconds: 160),
                          padding: const EdgeInsets.all(3),
                          decoration: BoxDecoration(
                            shape: BoxShape.circle,
                            border: Border.all(
                              color: seleccionado
                                  ? AppColors.primary
                                  : Colors.transparent,
                              width: 2.5,
                            ),
                          ),
                          child: AvatarMiembro(
                            avatarId: opcion.id,
                            tamano: 46,
                          ),
                        ),
                      );
                    }).toList(),
                  ),
                  const SizedBox(height: 24),

                  const Divider(color: AppColors.border, height: 1),
                  const SizedBox(height: 18),

                  // Botón Cerrar sesión
                  OutlinedButton.icon(
                    onPressed: _subiendoFoto ? null : _cerrarSesion,
                    icon: const Icon(Icons.logout_rounded, size: 19),
                    label: const Text('Cerrar sesión'),
                    style: OutlinedButton.styleFrom(
                      foregroundColor: AppColors.statusOutText,
                      side: const BorderSide(color: AppColors.statusOutBorder),
                      minimumSize: const Size(double.infinity, 48),
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(12),
                      ),
                    ),
                  ),
                ],
              );
            },
          ),
        ),
      ),
    );
  }
}