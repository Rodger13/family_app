import 'package:flutter/material.dart';
import '../models/miembro.dart';
import '../services/audio_service.dart';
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

    final tieneTexto =
        miembro.aviso != null && miembro.aviso!.trim().isNotEmpty;
    final audioUrl = miembro.audioUrl?.trim();
    final tieneAudioReal =
        miembro.tieneAudio && audioUrl != null && audioUrl.isNotEmpty;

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
            if (tieneAudioReal)
              Positioned(
                top: 0,
                left: 0,
                child: ValueListenableBuilder<String?>(
                  valueListenable: AudioService.instance.cambiosReproduciendoId,
                  builder: (context, reproduciendoId, _) {
                    final sonando = reproduciendoId == miembro.id;

                    return Material(
                      color: Colors.transparent,
                      child: InkWell(
                        onTap: () async {
                          try {
                            await AudioService.instance.alternarReproduccion(
                              miembroId: miembro.id,
                              audioUrl: audioUrl,
                            );
                          } catch (_) {
                            if (!context.mounted) return;
                            ScaffoldMessenger.of(context).showSnackBar(
                              const SnackBar(
                                content: Text(
                                  'No se pudo reproducir la nota de voz.',
                                  style: TextStyle(
                                    color: AppColors.statusOutText,
                                  ),
                                ),
                                backgroundColor: AppColors.statusOutBg,
                              ),
                            );
                          }
                        },
                        borderRadius: BorderRadius.circular(99),
                        child: Container(
                          width: 30,
                          height: 30,
                          decoration: BoxDecoration(
                            color: sonando
                                ? AppColors.primary
                                : AppColors.background,
                            shape: BoxShape.circle,
                            border: Border.all(
                              color: sonando
                                  ? AppColors.primary
                                  : AppColors.border,
                            ),
                          ),
                          child: Icon(
                            sonando
                                ? Icons.stop_rounded
                                : Icons.play_arrow_rounded,
                            color: sonando
                                ? AppColors.background
                                : AppColors.primary,
                            size: 18,
                          ),
                        ),
                      ),
                    );
                  },
                ),
              ),
            if (tieneTexto)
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