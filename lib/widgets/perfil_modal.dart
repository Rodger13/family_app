import 'package:flutter/material.dart';
import '../models/miembro.dart';
import '../screens/login_screen.dart';
import '../services/auth_service.dart';
import '../services/hogar_service.dart';
import '../theme/app_colors.dart';
import 'avatar_miembro.dart';

class PerfilModal extends StatelessWidget {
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

  void _cerrarSesion(BuildContext context) {
    AuthService.instance.cerrarSesion();
    Navigator.of(context).pushAndRemoveUntil(
      MaterialPageRoute(builder: (_) => const LoginScreen()),
      (route) => false,
    );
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
                      AvatarMiembro(avatarId: avatarActual, tamano: 54),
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
                  const SizedBox(height: 24),

                  const Text(
                    'Elige tu avatar',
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
                      final seleccionado = opcion.id == avatarActual;

                      return GestureDetector(
                        onTap: () {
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
                    onPressed: () => _cerrarSesion(context),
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