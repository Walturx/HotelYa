import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';
import 'package:hotel_ya/cubits/recovery_cubit.dart';
import 'package:hotel_ya/cubits/recovery_state.dart';

class ForgotPassword extends StatefulWidget {
  const ForgotPassword({super.key});

  @override
  State<ForgotPassword> createState() => _ForgotPasswordState();
}

class _ForgotPasswordState extends State<ForgotPassword> {
  final TextEditingController emailController = TextEditingController();
  final TextEditingController codeController = TextEditingController();
  final TextEditingController newPasswordController = TextEditingController();
  final TextEditingController confirmPasswordController =
      TextEditingController();
  bool _obscurePassword = true;
  bool _obscureConfirmPassword = true;
  RecoveryState _lastState = RecoveryInitial();

  @override
  void dispose() {
    emailController.dispose();
    codeController.dispose();
    newPasswordController.dispose();
    confirmPasswordController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return BlocConsumer<RecoveryCubit, RecoveryState>(
      listener: (context, state) {
        if (state is RecoveryError) {
          ScaffoldMessenger.of(
            context,
          ).showSnackBar(SnackBar(content: Text(state.error)));
        }
        if (state is RecoveryCodeSent) {
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(
              content: Text('Código de verificación: ${state.token}'),
              duration: const Duration(seconds: 6),
            ),
          );
        }
        if (state is RecoveryPasswordChanged) {
          context.go('/login');
        }
      },
      builder: (context, state) {
        if (state is RecoveryInitial ||
            state is RecoveryCodeSent ||
            state is RecoveryCodeValidated) {
          _lastState = state;
        }

        Widget current;
        if (_lastState is RecoveryCodeSent) {
          current = _buildCodeForm(context);
        } else if (_lastState is RecoveryCodeValidated) {
          current = _buildPasswordForm(context);
        } else {
          current = _buildEmailForm(context);
        }

        if (state is RecoveryLoading) {
          return Stack(
            children: [
              current,
              Container(
                color: Colors.black26,
                child: const Center(child: CircularProgressIndicator()),
              ),
            ],
          );
        }

        return current;
      },
    );
  }

  // ── Shell común (mismo lenguaje visual que el login) ────────────────────────
  Widget _shell({
    required String title,
    required String subtitle,
    required List<Widget> children,
  }) {
    final size = MediaQuery.sizeOf(context);

    return Scaffold(
      appBar: AppBar(
        centerTitle: true,
        elevation: 0,
        title: const Text('Recuperar contraseña'),
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(24),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            SizedBox(height: size.height * 0.03),
            Center(
              child: Image.asset(
                'assets/logo.png',
                width: size.height * 0.18,
                height: size.height * 0.18,
                fit: BoxFit.contain,
              ),
            ),
            SizedBox(height: size.height * 0.03),
            Text(
              title,
              textAlign: TextAlign.center,
              style: const TextStyle(fontSize: 20, fontWeight: FontWeight.bold),
            ),
            const SizedBox(height: 8),
            Text(
              subtitle,
              textAlign: TextAlign.center,
              style: TextStyle(fontSize: 14, color: Colors.grey.shade600),
            ),
            const SizedBox(height: 24),
            ...children,
          ],
        ),
      ),
    );
  }

  InputDecoration _deco({
    required String label,
    required IconData icon,
    Widget? suffixIcon,
    String? hint,
  }) => InputDecoration(
    labelText: label,
    hintText: hint,
    prefixIcon: Icon(icon),
    suffixIcon: suffixIcon,
    border: OutlineInputBorder(borderRadius: BorderRadius.circular(8)),
  );

  ButtonStyle get _buttonStyle => ElevatedButton.styleFrom(
    padding: const EdgeInsets.symmetric(vertical: 14),
    shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8)),
  );

  // ── Paso 1: Email ───────────────────────────────────────────────────────────
  Widget _buildEmailForm(BuildContext context) {
    return _shell(
      title: 'Ingresa tu correo',
      subtitle: 'Te enviaremos un código para restablecer tu contraseña.',
      children: [
        TextField(
          controller: emailController,
          keyboardType: TextInputType.emailAddress,
          decoration: _deco(
            label: 'Email',
            icon: Icons.email,
            hint: 'tu@email.com',
          ),
        ),
        const SizedBox(height: 24),
        ElevatedButton(
          onPressed: () =>
              context.read<RecoveryCubit>().sendCode(emailController.text),
          style: _buttonStyle,
          child: const Text('Enviar código', style: TextStyle(fontSize: 16)),
        ),
        const SizedBox(height: 12),
        TextButton(
          onPressed: () => context.go('/login'),
          child: const Text('Volver a iniciar sesión'),
        ),
      ],
    );
  }

  // ── Paso 2: Código ──────────────────────────────────────────────────────────
  Widget _buildCodeForm(BuildContext context) {
    final code = _lastState is RecoveryCodeSent
        ? (_lastState as RecoveryCodeSent).token
        : '';

    return _shell(
      title: 'Ingresa el código',
      subtitle: 'Escribe el código de 6 dígitos que enviamos a tu correo.',
      children: [
        TextField(
          controller: codeController,
          keyboardType: TextInputType.number,
          maxLength: 6,
          inputFormatters: [
            FilteringTextInputFormatter.digitsOnly,
            LengthLimitingTextInputFormatter(6),
          ],
          decoration: _deco(
            label: 'Código',
            icon: Icons.pin,
          ).copyWith(counterText: ''),
        ),
        if (code.isNotEmpty) ...[
          const SizedBox(height: 8),
          Text(
            'Código (modo demo, sin correo): $code',
            style: TextStyle(fontSize: 13, color: Colors.grey.shade600),
          ),
        ],
        const SizedBox(height: 24),
        ElevatedButton(
          onPressed: () =>
              context.read<RecoveryCubit>().validateCode(codeController.text),
          style: _buttonStyle,
          child: const Text('Validar código', style: TextStyle(fontSize: 16)),
        ),
      ],
    );
  }

  // ── Paso 3: Nueva contraseña ─────────────────────────────────────────────────
  Widget _buildPasswordForm(BuildContext context) {
    return _shell(
      title: 'Nueva contraseña',
      subtitle: 'Elige una contraseña nueva para tu cuenta.',
      children: [
        TextField(
          controller: newPasswordController,
          obscureText: _obscurePassword,
          decoration: _deco(
            label: 'Nueva contraseña',
            icon: Icons.lock,
            suffixIcon: IconButton(
              icon: Icon(
                _obscurePassword ? Icons.visibility_off : Icons.visibility,
              ),
              onPressed: () =>
                  setState(() => _obscurePassword = !_obscurePassword),
            ),
          ),
        ),
        const SizedBox(height: 16),
        TextField(
          controller: confirmPasswordController,
          obscureText: _obscureConfirmPassword,
          decoration: _deco(
            label: 'Confirmar contraseña',
            icon: Icons.lock,
            suffixIcon: IconButton(
              icon: Icon(
                _obscureConfirmPassword
                    ? Icons.visibility_off
                    : Icons.visibility,
              ),
              onPressed: () => setState(
                () => _obscureConfirmPassword = !_obscureConfirmPassword,
              ),
            ),
          ),
        ),
        const SizedBox(height: 24),
        ElevatedButton(
          onPressed: () => context.read<RecoveryCubit>().changePassword(
            emailController.text,
            codeController.text,
            newPasswordController.text,
            confirmPasswordController.text,
          ),
          style: _buttonStyle,
          child: const Text(
            'Cambiar contraseña',
            style: TextStyle(fontSize: 16),
          ),
        ),
      ],
    );
  }
}
