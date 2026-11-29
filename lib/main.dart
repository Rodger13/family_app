import 'package:flutter/material.dart';
import 'package:supabase_flutter/supabase_flutter.dart';
import 'config/supabase_config.dart';
import 'screens/dashboard_screen.dart';
import 'screens/login_screen.dart';
import 'services/auth_service.dart';
import 'theme/app_theme.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();

  await Supabase.initialize(
    url: SupabaseConfig.url,
    publishableKey: SupabaseConfig.anonKey,
  );

  final sesionActiva = await AuthService.instance.restaurarSesion();

  runApp(FamilyApp(sesionActiva: sesionActiva));
}

class FamilyApp extends StatelessWidget {
  final bool sesionActiva;

  const FamilyApp({super.key, required this.sesionActiva});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'FamilyApp',
      debugShowCheckedModeBanner: false,
      theme: AppTheme.darkTheme,
      home: sesionActiva ? const DashboardScreen() : const LoginScreen(),
    );
  }
}