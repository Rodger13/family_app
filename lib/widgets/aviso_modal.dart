import 'package:flutter/material.dart';
import '../models/miembro.dart';
import '../services/hogar_service.dart';
import '../theme/app_colors.dart';

class AvisoModal extends StatefulWidget {
  final Miembro miembro;

  const AvisoModal({super.key, required this.miembro});

  static Future<void> mostrar(BuildContext context, Miembro miembro) {
    return showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: AppColors.surface,
      barrierColor: Colors.black.withValues(alpha: 0.65),
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
      ),
      builder: (_) => AvisoModal(miembro: miembro),
    );
  }

  @override
  State<AvisoModal> createState() => _AvisoModalState();
}

class _AvisoModalState extends State<AvisoModal> {
  late final TextEditingController _textoController;
  bool _grabando = false;
  bool _audioAdjunto = false;

  static const _chipsRapidos = [
    'Tráfico',
    'Guárdenme cena',
    'Traigo visitas',
  ];

  @override
  void initState() {
    super.initState();
    _textoController = TextEditingController(text: widget.miembro.aviso ?? '');
    _audioAdjunto = widget.miembro.tieneAudio;
  }

  @override
  void dispose() {
    _textoController.dispose();
    super.dispose();
  }

  void _aplicarChip(String texto) {
    setState(() {
      _textoController.text = texto;
    });
  }

  Future<void> _publicar() async {
    await HogarService.instance.publicarAviso(
      miembroId: widget.miembro.id,
      texto: _textoController.text.trim(),
      tieneAudio: _audioAdjunto,
    );

    if (!mounted) return;
    Navigator.pop(context);
    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(
        content: Text('Estado actualizado'),
        backgroundColor: AppColors.statusInBg,
      ),
    );
  }
  Future<void> _quitarEstado() async {
    await HogarService.instance.publicarAviso(
      miembroId: widget.miembro.id,
      texto: null,
      tieneAudio: false,
    );

    if (!mounted) return;
    Navigator.pop(context);
    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(
        content: Text('Estado eliminado'),
        duration: Duration(seconds: 2),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final espacioTeclado = MediaQuery.of(context).viewInsets.bottom;

    return Padding(
      padding: EdgeInsets.fromLTRB(20, 12, 20, 24 + espacioTeclado),
      child: Center(
        heightFactor: 1,
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 420),
          child: Column(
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

              const Text(
                'Dejar un aviso',
                style: TextStyle(
                  color: AppColors.textPrimary,
                  fontSize: 20,
                  fontWeight: FontWeight.bold,
                ),
              ),
              const SizedBox(height: 16),

              // Caja de texto
              TextField(
                controller: _textoController,
                maxLines: 3,
                style: const TextStyle(
                  color: AppColors.textPrimary,
                  fontSize: 14,
                ),
                decoration: InputDecoration(
                  filled: true,
                  fillColor: AppColors.background,
                  hintText: 'Ej. Llego tarde por el tráfico, guárdenme cena...',
                  hintStyle: const TextStyle(color: AppColors.textHint),
                  enabledBorder: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(12),
                    borderSide: const BorderSide(color: AppColors.border),
                  ),
                  focusedBorder: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(12),
                    borderSide: const BorderSide(
                      color: AppColors.primary,
                      width: 1.5,
                    ),
                  ),
                ),
              ),
              const SizedBox(height: 14),

              // Chips de respuestas rápidas
              Wrap(
                spacing: 8,
                runSpacing: 8,
                children: _chipsRapidos.map((chip) {
                  return InkWell(
                    onTap: () => _aplicarChip(chip),
                    borderRadius: BorderRadius.circular(99),
                    child: Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 14,
                        vertical: 8,
                      ),
                      decoration: BoxDecoration(
                        color: AppColors.background,
                        borderRadius: BorderRadius.circular(99),
                        border: Border.all(color: AppColors.border),
                      ),
                      child: Text(
                        chip,
                        style: const TextStyle(
                          color: AppColors.textLabel,
                          fontSize: 12,
                          fontWeight: FontWeight.w500,
                        ),
                      ),
                    ),
                  );
                }).toList(),
              ),
              const SizedBox(height: 20),

              // Bloque de Nota de Voz (simulación interactiva para Etapa 1)
              GestureDetector(
                onLongPressStart: (_) => setState(() => _grabando = true),
                onLongPressEnd: (_) => setState(() {
                  _grabando = false;
                  _audioAdjunto = true;
                }),
                onTap: () => setState(() => _audioAdjunto = !_audioAdjunto),
                child: AnimatedContainer(
                  duration: const Duration(milliseconds: 180),
                  padding: const EdgeInsets.symmetric(
                    horizontal: 14,
                    vertical: 12,
                  ),
                  decoration: BoxDecoration(
                    color: AppColors.background,
                    borderRadius: BorderRadius.circular(12),
                    border: Border.all(
                      color: _grabando
                          ? AppColors.statusOutBorder
                          : (_audioAdjunto
                              ? AppColors.primary
                              : AppColors.border),
                    ),
                  ),
                  child: Row(
                    children: [
                      Container(
                        width: 40,
                        height: 40,
                        decoration: BoxDecoration(
                          color: _grabando
                              ? AppColors.statusOutBorder
                              : AppColors.primary,
                          shape: BoxShape.circle,
                        ),
                        child: Icon(
                          _audioAdjunto ? Icons.check : Icons.mic,
                          color: AppColors.background,
                          size: 22,
                        ),
                      ),
                      const SizedBox(width: 14),
                      Expanded(
                        child: Text(
                          _grabando
                              ? 'Grabando nota de voz...'
                              : (_audioAdjunto
                                  ? 'Nota de voz adjunta (toca para quitar)'
                                  : 'Mantén presionado para grabar audio'),
                          style: TextStyle(
                            color: _audioAdjunto
                                ? AppColors.primary
                                : AppColors.textSecondary,
                            fontSize: 13,
                            fontWeight: FontWeight.w500,
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
              ),
              const SizedBox(height: 22),

              ElevatedButton(
                onPressed: _publicar,
                child: const Text('Publicar estado'),
              ),
              if (widget.miembro.tieneAviso) ...[
                const SizedBox(height: 10),
                OutlinedButton(
                  onPressed: _quitarEstado,
                  style: OutlinedButton.styleFrom(
                    foregroundColor: AppColors.statusOutText,
                    side: const BorderSide(color: AppColors.statusOutBorder),
                    minimumSize: const Size(double.infinity, 48),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(12),
                    ),
                  ),
                  child: const Text('Quitar estado'),
                ),
              ],
            ],
          ),
        ),
      ),
    );
  }
}