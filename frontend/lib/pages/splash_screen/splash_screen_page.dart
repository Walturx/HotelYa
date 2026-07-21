import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';

import 'package:hotel_ya/repositories/user_repository.dart';

class SplashScreenPage extends StatefulWidget {
  const SplashScreenPage({super.key});

  @override
  State<SplashScreenPage> createState() => _SplashScreenPageState();
}

class _SplashScreenPageState extends State<SplashScreenPage> {
  final UserRepository _userRepository = UserRepository();

  @override
  void initState() {
    super.initState();
    _bootstrap();
  }

  /// Decide la pantalla inicial:
  /// - Si hay una sesión guardada y su token sigue vigente -> Home.
  /// - Si no hay sesión o el token expiró -> Login (limpiando lo local).
  Future<void> _bootstrap() async {
    // Pequeña pausa para mostrar el logo.
    await Future.delayed(const Duration(seconds: 2));

    final user = await _userRepository.restoreSession();
    if (!mounted) return;

    if (user != null && await _userRepository.validateSession()) {
      if (mounted) context.go('/home');
      return;
    }

    // Sesión inexistente o inválida: limpiamos y vamos al login.
    await _userRepository.clearLocalSession();
    if (mounted) context.go('/login');
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Image.asset(
              'assets/logo.png',
              width: 120,
              height: 120,
              fit: BoxFit.contain,
            ),
            const SizedBox(height: 24),
            const Text(
              'HotelYa',
              style: TextStyle(fontSize: 32, fontWeight: FontWeight.bold),
            ),
            const SizedBox(height: 48),
            const CircularProgressIndicator(),
          ],
        ),
      ),
    );
  }
}
