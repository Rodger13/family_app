import 'package:flutter/material.dart';
import '../models/miembro.dart';
import '../theme/app_colors.dart';
import 'avatar_miembro.dart';

class MiembroCard extends StatelessWidget {
  final Miembro miembro;
  final VoidCallback onTap;
  final VoidCallback onLongPress;

  const MiembroCard({
    super.key,
    required this.miembro,
    required this.onTap,
    required this.onLongPress,
  });

  @override
  Widget build(BuildContext context) {
    final colorBorde =
        miembro.enCasa ? AppColors.statusInBorder : AppColors.statusOutBorder;
    final colorFondoBadge =
        miembro.enCasa ? AppColors.statusInBg : AppColors.statusOutBg;
    final colorTextoBadge =
        miembro.enCasa ? AppColors.statusInText : AppColors.statusOutText;

    return InkWell(
      onTap: onTap,
      onLongPress: onLongPress,
      borderRadius: BorderRadius.circular(16),
      child: Container(
        padding: const EdgeInsets.all(14),
        decoration: BoxDecoration(
          color: AppColors.surface,
          borderRadius: BorderRadius.circular(16),
          border: Border.all(color: colorBorde, width: 1.2),
        ),
        child: Stack(
          children: [
            if (miembro.tieneAviso)
              const Positioned(
                top: 0,
                right: 0,
                child: Icon(
                  Icons.chat_bubble_outline,
                  color: AppColors.textPrimary,
                  size: 18,
                ),
              ),
            Center(
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  // Avatar circular
                  AvatarMiembro(
                    avatarId: miembro.avatarId,
                    avatarUrl: miembro.avatarUrl,
                    tamano: 56,
                  ),
                  const SizedBox(height: 12),
                  Text(
                    miembro.nombre,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: const TextStyle(
                      color: AppColors.textPrimary,
                      fontSize: 15,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                  const SizedBox(height: 10),
                  // Píldora En casa / Fuera
                  Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 16,
                      vertical: 5,
                    ),
                    decoration: BoxDecoration(
                      color: colorFondoBadge,
                      borderRadius: BorderRadius.circular(99),
                    ),
                    child: Text(
                      miembro.enCasa ? 'En casa' : 'Fuera',
                      style: TextStyle(
                        color: colorTextoBadge,
                        fontSize: 12,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}