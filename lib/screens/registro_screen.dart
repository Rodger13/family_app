import 'dart:math';
import 'package:flutter/material.dart';
import '../models/usuario.dart';
import '../services/auth_service.dart';
import '../theme/app_colors.dart';
import '../widgets/custom_text_field.dart';
import 'dashboard_screen.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

class RegistroScreen extends StatefulWidget {
  const RegistroScreen({super.key});

  @override
  State<RegistroScreen> createState() => _RegistroScreenState();
}

class _RegistroScreenState extends State<RegistroScreen> {
  final _formKey = GlobalKey<FormState>();
  final _nombreController = TextEditingController();
  final _correoController = TextEditingController();
  final _contrasenaController = TextEditingController();
  final _hogarController = TextEditingController();
  final _codigoController = TextEditingController();

  RolUsuario _rolSeleccionado = RolUsuario.usuario;
  bool _cargando = false;

  @override
  void dispose() {
    _nombreController.dispose();
    _correoController.dispose();
    _contrasenaController.dispose();
    _hogarController.dispose();
    _codigoController.dispose();
    super.dispose();
  }

  void _generarCodigoFamiliar() {
    final numero = 1000 + Random().nextInt(9000);
    setState(() {
      _codigoController.text = 'FAMILY-$numero';
    });
  }

  Future<void> _registrar() async {
    if (!_formKey.currentState!.validate()) return;

    setState(() => _cargando = true);
    try {
      final esAdmin = _rolSeleccionado == RolUsuario.admin;
      if (esAdmin) {
        await AuthService.instance.registrarAdmin(
          nombre: _nombreController.text.trim(),
          correo: _correoController.text.trim(),
          contrasena: _contrasenaController.text,
          nombreHogar: _hogarController.text.trim(),
          codigoFamiliar: _codigoController.text.trim(),
        );
      } else {
        await AuthService.instance.registrarUsuario(
          nombre: _nombreController.text.trim(),
          correo: _correoController.text.trim(),
          contrasena: _contrasenaController.text,
          codigoFamiliar: _codigoController.text.trim(),
        );
      }

      if (!mounted) return;
      Navigator.pushAndRemoveUntil(
        context,
        MaterialPageRoute(builder: (_) => const DashboardScreen()),
        (route) => false,
      );
    } on AuthException catch (e) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(e.message),
          backgroundColor: AppColors.statusOutBg,
        ),
      );
    } on PostgrestException catch (e) {
      if (!mounted) return;
      final mensaje = e.code == '23505'
          ? 'Ese código familiar ya está en uso. Genera otro.'
          : e.message;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(mensaje),
          backgroundColor: AppColors.statusOutBg,
        ),
      );
    } catch (e) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(e.toString().replaceFirst('Exception: ', '')),
          backgroundColor: AppColors.statusOutBg,
        ),
      );
    } finally {
      if (mounted) setState(() => _cargando = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final esAdmin = _rolSeleccionado == RolUsuario.admin;

    return Scaffold(
      body: SafeArea(
        child: Center(
          child: SingleChildScrollView(
            padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 28),
            child: ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: 420),
              child: Form(
                key: _formKey,
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const Text(
                      'Crear cuenta',
                      style: TextStyle(
                        fontSize: 26,
                        fontWeight: FontWeight.bold,
                        color: AppColors.textPrimary,
                      ),
                    ),
                    const SizedBox(height: 6),
                    Text(
                      esAdmin
                          ? 'Configura tu nuevo hogar'
                          : 'Únete a tu hogar familiar',
                      style: const TextStyle(
                        fontSize: 14,
                        color: AppColors.textSecondary,
                      ),
                    ),
                    const SizedBox(height: 24),

                    // Selector de Rol (Usuario | Administrador)
                    Container(
                      padding: const EdgeInsets.all(4),
                      decoration: BoxDecoration(
                        color: AppColors.surface,
                        borderRadius: BorderRadius.circular(12),
                        border: Border.all(color: AppColors.border),
                      ),
                      child: Row(
                        children: [
                          _PestanaRol(
                            titulo: 'Usuario',
                            seleccionado: !esAdmin,
                            onTap: () => setState(
                              () => _rolSeleccionado = RolUsuario.usuario,
                            ),
                          ),
                          _PestanaRol(
                            titulo: 'Administrador',
                            seleccionado: esAdmin,
                            onTap: () => setState(
                              () => _rolSeleccionado = RolUsuario.admin,
                            ),
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(height: 24),

                    CustomTextField(
                      etiqueta: 'Nombre',
                      placeholder: 'Ej. Roger',
                      controller: _nombreController,
                      validador: (v) => (v == null || v.trim().isEmpty)
                          ? 'Ingresa tu nombre'
                          : null,
                    ),
                    const SizedBox(height: 16),

                    CustomTextField(
                      etiqueta: 'Correo electrónico',
                      placeholder: 'ejemplo@correo.com',
                      controller: _correoController,
                      tipoTeclado: TextInputType.emailAddress,
                      validador: (v) => (v == null || !v.contains('@'))
                          ? 'Ingresa un correo válido'
                          : null,
                    ),
                    const SizedBox(height: 16),

                    CustomTextField(
                      etiqueta: 'Contraseña',
                      placeholder: '••••••••',
                      controller: _contrasenaController,
                      esContrasena: true,
                      validador: (v) => (v == null || v.length < 6)
                          ? 'Mínimo 6 caracteres'
                          : null,
                    ),
                    const SizedBox(height: 16),

                    if (esAdmin) ...[
                      CustomTextField(
                        etiqueta: 'Nombre del Hogar',
                        placeholder: 'Ej. Casa Familia Paco',
                        controller: _hogarController,
                        validador: (v) => (v == null || v.trim().isEmpty)
                            ? 'Ingresa el nombre del hogar'
                            : null,
                      ),
                      const SizedBox(height: 16),
                    ],

                    CustomTextField(
                      etiqueta: esAdmin
                          ? 'Crea tu Código Familiar'
                          : 'Código Familiar',
                      placeholder: 'Ej. FAMILY-2026',
                      controller: _codigoController,
                      resaltado: true,
                      iconoDerecho: esAdmin
                          ? IconButton(
                              tooltip: 'Generar código',
                              icon: const Icon(
                                Icons.refresh,
                                color: AppColors.primary,
                              ),
                              onPressed: _generarCodigoFamiliar,
                            )
                          : const Icon(
                              Icons.shield_outlined,
                              color: AppColors.primary,
                              size: 20,
                            ),
                      validador: (v) => (v == null || v.trim().length < 4)
                          ? 'Ingresa un código familiar válido'
                          : null,
                    ),
                    const SizedBox(height: 28),

                    ElevatedButton(
                      onPressed: _cargando ? null : _registrar,
                      child: _cargando
                          ? const SizedBox(
                              height: 20,
                              width: 20,
                              child: CircularProgressIndicator(
                                strokeWidth: 2,
                                color: AppColors.background,
                              ),
                            )
                          : Text(esAdmin ? 'Crear Hogar' : 'Unirme al Hogar'),
                    ),
                    const SizedBox(height: 20),

                    Row(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        const Text(
                          '¿Ya tienes cuenta? ',
                          style: TextStyle(
                            color: AppColors.textSecondary,
                            fontSize: 14,
                          ),
                        ),
                        GestureDetector(
                          onTap: () => Navigator.pop(context),
                          child: const Text(
                            'Inicia sesión',
                            style: TextStyle(
                              color: AppColors.primary,
                              fontSize: 14,
                              fontWeight: FontWeight.w600,
                            ),
                          ),
                        ),
                      ],
                    ),
                  ],
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}

class _PestanaRol extends StatelessWidget {
  final String titulo;
  final bool seleccionado;
  final VoidCallback onTap;

  const _PestanaRol({
    required this.titulo,
    required this.seleccionado,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return Expanded(
      child: GestureDetector(
        onTap: onTap,
        child: AnimatedContainer(
          duration: const Duration(milliseconds: 180),
          height: 40,
          alignment: Alignment.center,
          decoration: BoxDecoration(
            color: seleccionado ? AppColors.primary : Colors.transparent,
            borderRadius: BorderRadius.circular(9),
          ),
          child: Text(
            titulo,
            style: TextStyle(
              color: seleccionado
                  ? AppColors.background
                  : AppColors.textSecondary,
              fontSize: 14,
              fontWeight: seleccionado ? FontWeight.w600 : FontWeight.w500,
            ),
          ),
        ),
      ),
    );
  }
}