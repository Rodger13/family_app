import 'dart:async';
import 'package:flutter/material.dart';

class TextoMaquinaEscribir extends StatefulWidget {
  final String texto;
  final TextStyle? style;
  final Duration velocidad;
  final bool animar;

  const TextoMaquinaEscribir({
    super.key,
    required this.texto,
    this.style,
    this.velocidad = const Duration(milliseconds: 22),
    this.animar = true,
  });

  @override
  State<TextoMaquinaEscribir> createState() => _TextoMaquinaEscribirState();
}

class _TextoMaquinaEscribirState extends State<TextoMaquinaEscribir> {
  Timer? _timer;
  int _indice = 0;
  late List<String> _caracteres;

  @override
  void initState() {
    super.initState();
    _iniciarAnimacion();
  }

  @override
  void didUpdateWidget(covariant TextoMaquinaEscribir oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.texto != widget.texto) {
      _iniciarAnimacion();
    }
  }

  void _iniciarAnimacion() {
    _timer?.cancel();
    _caracteres = widget.texto.characters.toList();

    if (!widget.animar || _caracteres.isEmpty) {
      _indice = _caracteres.length;
      return;
    }

    _indice = 0;
    _timer = Timer.periodic(widget.velocidad, (timer) {
      if (!mounted) {
        timer.cancel();
        return;
      }

      if (_indice < _caracteres.length) {
        setState(() => _indice++);
      } else {
        timer.cancel();
      }
    });
  }

  @override
  void dispose() {
    _timer?.cancel();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final escribiendo = _indice < _caracteres.length;
    final textoVisible = _caracteres.take(_indice).join();

    return Text(
      escribiendo ? '$textoVisible▍' : textoVisible,
      style: widget.style,
    );
  }
}