import 'dart:async';
import 'package:flutter/material.dart';
import '../models/miembro.dart';
import '../services/audio_service.dart';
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
  static const int _maxSegundos = 60;
  static const _chipsRapidos = [
    'Tráfico',
    'Guárdenme cena',
    'Traigo visitas',
  ];

  late final TextEditingController _textoController;

  bool _grabando = false;
  bool _publicando = false;
  bool _audioAdjunto = false;
  String? _audioUrlExistente;
  GrabacionAudio? _nuevaGrabacion;

  Timer? _timerGrabacion;
  int _segundosGrabando = 0;
  int? _duracionGrabada;

  @override
  void initState() {
    super.initState();
    _textoController = TextEditingController(text: widget.miembro.aviso ?? '');
    _audioUrlExistente = widget.miembro.audioUrl;
    _audioAdjunto = widget.miembro.tieneAudio &&
        _audioUrlExistente != null &&
        _audioUrlExistente!.isNotEmpty;
  }

  @override
  void dispose() {
    _timerGrabacion?.cancel();
    if (_grabando) {
      AudioService.instance.cancelarGrabacion();
    }
    _textoController.dispose();
    super.dispose();
  }

  String _formatearTiempo(int segundos) {
    final min = (segundos ~/ 60).toString().padLeft(2, '0');
    final seg = (segundos % 60).toString().padLeft(2, '0');
    return '$min:$seg';
  }

  void _aplicarChip(String texto) {
    setState(() {
      _textoController.text = texto;
    });
  }

  Future<void> _alternarGrabacion() async {
    if (_publicando) return;
    if (_grabando) {
      await _detenerGrabacion();
    } else {
      await _iniciarGrabacion();
    }
  }

  Future<void> _iniciarGrabacion() async {
    try {
      final iniciado = await AudioService.instance.iniciarGrabacion();
      if (!iniciado) {
        if (!mounted) return;
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text(
              'Necesitas otorgar permiso de micrófono para grabar una nota de voz.',
              style: TextStyle(color: AppColors.statusOutText),
            ),
            backgroundColor: AppColors.statusOutBg,
          ),
        );
        return;
      }

      if (!mounted) return;
      setState(() {
        _grabando = true;
        _segundosGrabando = 0;
      });

      _timerGrabacion?.cancel();
      _timerGrabacion = Timer.periodic(const Duration(seconds: 1), (_) {
        if (!mounted) return;
        setState(() => _segundosGrabando++);
        if (_segundosGrabando >= _maxSegundos) {
          _detenerGrabacion();
        }
      });
    } catch (e) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(
            'No se pudo iniciar la grabación: $e',
            style: const TextStyle(color: AppColors.statusOutText),
          ),
          backgroundColor: AppColors.statusOutBg,
        ),
      );
    }
  }

  Future<void> _detenerGrabacion() async {
    _timerGrabacion?.cancel();
    _timerGrabacion = null;

    try {
      final grabacion = await AudioService.instance.detenerGrabacion();
      if (!mounted) return;

      if (grabacion == null) {
        setState(() => _grabando = false);
        return;
      }

      setState(() {
        _grabando = false;
        _nuevaGrabacion = grabacion;
        _audioAdjunto = true;
        _duracionGrabada = _segundosGrabando == 0 ? 1 : _segundosGrabando;
      });
    } catch (e) {
      if (!mounted) return;
      setState(() => _grabando = false);
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(
            'Error al guardar la grabación: $e',
            style: const TextStyle(color: AppColors.statusOutText),
          ),
          backgroundColor: AppColors.statusOutBg,
        ),
      );
    }
  }

  void _eliminarAudioAdjunto() {
    if (_publicando) return;
    setState(() {
      _nuevaGrabacion = null;
      _audioUrlExistente = null;
      _audioAdjunto = false;
      _duracionGrabada = null;
    });
  }

  Future<void> _publicar() async {
    if (_publicando) return;

    if (_grabando) {
      await _detenerGrabacion();
    }

    setState(() => _publicando = true);

    try {
      String? audioUrlFinal;

      if (_audioAdjunto) {
        if (_nuevaGrabacion != null) {
          audioUrlFinal = await HogarService.instance.subirNotaVoz(
            miembroId: widget.miembro.id,
            bytes: _nuevaGrabacion!.bytes,
            extension: _nuevaGrabacion!.extension,
          );
        } else {
          audioUrlFinal = _audioUrlExistente;
        }
      }

      final tieneAudioFinal =
          _audioAdjunto && audioUrlFinal != null && audioUrlFinal.isNotEmpty;

      await HogarService.instance.publicarAviso(
        miembroId: widget.miembro.id,
        texto: _textoController.text.trim(),
        tieneAudio: tieneAudioFinal,
        audioUrl: audioUrlFinal,
      );

      if (!mounted) return;
      Navigator.pop(context);
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Estado actualizado'),
          backgroundColor: AppColors.statusInBg,
        ),
      );
    } catch (e) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(
            'No se pudo publicar el estado: $e',
            style: const TextStyle(color: AppColors.statusOutText),
          ),
          backgroundColor: AppColors.statusOutBg,
        ),
      );
    } finally {
      if (mounted) setState(() => _publicando = false);
    }
  }

  Future<void> _quitarEstado() async {
    if (_publicando) return;
    setState(() => _publicando = true);

    try {
      await AudioService.instance.detenerReproduccion();
      await HogarService.instance.publicarAviso(
        miembroId: widget.miembro.id,
        texto: null,
        tieneAudio: false,
        audioUrl: null,
      );

      if (!mounted) return;
      Navigator.pop(context);
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Estado eliminado'),
          duration: Duration(seconds: 2),
        ),
      );
    } finally {
      if (mounted) setState(() => _publicando = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final espacioTeclado = MediaQuery.of(context).viewInsets.bottom;

    String textoAudio;
    if (_grabando) {
      textoAudio =
          'Grabando... ${_formatearTiempo(_segundosGrabando)} (toca para detener)';
    } else if (_audioAdjunto) {
      textoAudio = _duracionGrabada != null
          ? 'Nota de voz lista (${_formatearTiempo(_duracionGrabada!)})'
          : 'Nota de voz adjunta (toca para grabar otra)';
    } else {
      textoAudio = 'Toca para grabar una nota de voz';
    }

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
                enabled: !_publicando,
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
                    onTap: _publicando ? null : () => _aplicarChip(chip),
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

              // Bloque de Nota de Voz real
              InkWell(
                onTap: _alternarGrabacion,
                borderRadius: BorderRadius.circular(12),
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
                          _grabando
                              ? Icons.stop_rounded
                              : (_audioAdjunto
                                  ? Icons.mic_rounded
                                  : Icons.mic_none_rounded),
                          color: AppColors.background,
                          size: 22,
                        ),
                      ),
                      const SizedBox(width: 14),
                      Expanded(
                        child: Text(
                          textoAudio,
                          style: TextStyle(
                            color: _grabando
                                ? AppColors.statusOutText
                                : (_audioAdjunto
                                    ? AppColors.primary
                                    : AppColors.textSecondary),
                            fontSize: 13,
                            fontWeight: FontWeight.w500,
                          ),
                        ),
                      ),
                      if (_audioAdjunto && !_grabando)
                        IconButton(
                          onPressed: _eliminarAudioAdjunto,
                          tooltip: 'Quitar nota de voz',
                          icon: const Icon(
                            Icons.delete_outline_rounded,
                            color: AppColors.statusOutText,
                            size: 20,
                          ),
                        ),
                    ],
                  ),
                ),
              ),
              const SizedBox(height: 22),

              ElevatedButton(
                onPressed: _publicando ? null : _publicar,
                child: _publicando
                    ? const SizedBox(
                        width: 20,
                        height: 20,
                        child: CircularProgressIndicator(
                          strokeWidth: 2,
                          color: AppColors.background,
                        ),
                      )
                    : const Text('Publicar estado'),
              ),
              if (widget.miembro.tieneAviso) ...[
                const SizedBox(height: 10),
                OutlinedButton(
                  onPressed: _publicando ? null : _quitarEstado,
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