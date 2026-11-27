import 'package:flutter/material.dart';
import '../theme/app_colors.dart';

class CustomTextField extends StatefulWidget {
  final String etiqueta;
  final String placeholder;
  final TextEditingController controller;
  final bool esContrasena;
  final bool resaltado;
  final TextInputType tipoTeclado;
  final Widget? iconoDerecho;
  final String? Function(String?)? validador;

  const CustomTextField({
    super.key,
    required this.etiqueta,
    required this.placeholder,
    required this.controller,
    this.esContrasena = false,
    this.resaltado = false,
    this.tipoTeclado = TextInputType.text,
    this.iconoDerecho,
    this.validador,
  });

  @override
  State<CustomTextField> createState() => _CustomTextFieldState();
}

class _CustomTextFieldState extends State<CustomTextField> {
  late bool _ocultarTexto;

  @override
  void initState() {
    super.initState();
    _ocultarTexto = widget.esContrasena;
  }

  @override
  Widget build(BuildContext context) {
    final bordeResaltado = OutlineInputBorder(
      borderRadius: BorderRadius.circular(12),
      borderSide: const BorderSide(color: AppColors.primary, width: 1.5),
    );

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          widget.etiqueta,
          style: const TextStyle(
            color: AppColors.textLabel,
            fontSize: 13,
            fontWeight: FontWeight.w500,
          ),
        ),
        const SizedBox(height: 8),
        TextFormField(
          controller: widget.controller,
          obscureText: _ocultarTexto,
          keyboardType: widget.tipoTeclado,
          validator: widget.validador,
          style: const TextStyle(color: AppColors.textPrimary, fontSize: 14),
          decoration: InputDecoration(
            hintText: widget.placeholder,
            enabledBorder: widget.resaltado ? bordeResaltado : null,
            suffixIcon: widget.esContrasena
                ? IconButton(
                    icon: Icon(
                      _ocultarTexto
                          ? Icons.visibility_off_outlined
                          : Icons.visibility_outlined,
                      color: AppColors.textHint,
                      size: 20,
                    ),
                    onPressed: () {
                      setState(() => _ocultarTexto = !_ocultarTexto);
                    },
                  )
                : widget.iconoDerecho,
          ),
        ),
      ],
    );
  }
}