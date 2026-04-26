import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:frontend/l10n/app_localizations.dart';
import '../../core/constants.dart';
import '../../shared/widgets.dart';
import 'auth_provider.dart';
import 'register_screen.dart';
import '../dashboard/home_screen.dart';

class LoginScreen extends ConsumerStatefulWidget {
  const LoginScreen({super.key});

  @override
  ConsumerState<LoginScreen> createState() => _LoginScreenState();
}

class _LoginScreenState extends ConsumerState<LoginScreen> {
  final _emailController = TextEditingController();
  final _passwordController = TextEditingController();
  bool _isPhoneInput = false;

  @override
  void initState() {
    super.initState();
    _emailController.addListener(_onEmailChanged);
  }

  void _onEmailChanged() {
    final text = _emailController.text;
    // Simple heuristic: if it has digits and no '@', assume phone/OTP
    final isPhone = text.isNotEmpty && !text.contains('@') && RegExp(r'^[0-9+]+$').hasMatch(text);
    if (isPhone != _isPhoneInput) {
      // Clear password field when switching
      _passwordController.clear();
      setState(() {
        _isPhoneInput = isPhone;
      });
    }
  }

  @override
  void dispose() {
    _emailController.removeListener(_onEmailChanged);
    _emailController.dispose();
    _passwordController.dispose();
    super.dispose();
  }

  void _handleLogin() async {
    final loc = AppLocalizations.of(context);
    if (_emailController.text.isEmpty || _passwordController.text.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text(loc?.fillAllFields ?? 'Please fill all fields')),
      );
      return;
    }

    final success = await ref.read(authProvider.notifier).login(
      _emailController.text.trim(),
      _passwordController.text,
    );

    if (success && mounted) {
      Navigator.of(context).pushReplacement(
        MaterialPageRoute(builder: (_) => const DashboardScreen()),
      );
    } else if (mounted) {
      final error = ref.read(authProvider).error;
      if (error != null) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text(error)),
        );
      }
    }
  }

  void _handleGoogleLogin() async {
    final success = await ref.read(authProvider.notifier).loginWithGoogle();
     if (success && mounted) {
      Navigator.of(context).pushReplacement(
        MaterialPageRoute(builder: (_) => const DashboardScreen()),
      );
    } else if (mounted) {
      final error = ref.read(authProvider).error;
      if (error != null) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text(error)),
        );
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final authState = ref.watch(authProvider);

    final loc = AppLocalizations.of(context);
    return Scaffold(
      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(24.0),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const SizedBox(height: 60),
              Center(
                child: Text(
                  'CropOra',
                  style: TextStyle(
                    fontSize: 32,
                    fontWeight: FontWeight.bold,
                    color: AppColors.primary,
                    fontFamily: 'Inter',
                  ),
                ),
              ),
              const SizedBox(height: 8),
              Center(
                child: Text(loc?.smartFarming ?? 'SMART FARMING WITH AI', style: AppTextStyles.caption.copyWith(color: AppColors.primary, fontWeight: FontWeight.bold, letterSpacing: 2)),
              ),
              const SizedBox(height: 60),
              Text(loc?.loginTitle ?? 'Welcome Back', style: AppTextStyles.heading1),
              const SizedBox(height: 8),
              Text(loc?.loginSubtitle ?? 'Login to access your agricultural tools', style: AppTextStyles.body2),
              const SizedBox(height: 32),
              CustomTextField(
                controller: _emailController, // Still named emailController for convenience, handles both
                hint: loc?.emailOrPhone ?? 'Email/Mobile Number',
                prefixIcon: Icons.person_outline,
                keyboardType: TextInputType.emailAddress, // emailAddress shows both letters and numbers
              ),
              const SizedBox(height: 16),
              CustomTextField(
                controller: _passwordController,
                hint: _isPhoneInput ? (loc?.otpHint ?? 'OTP (Enter 123456)') : (loc?.password ?? 'Password'),
                isPassword: !_isPhoneInput,
                prefixIcon: _isPhoneInput ? Icons.message_outlined : Icons.lock_outline,
                keyboardType: _isPhoneInput ? TextInputType.number : TextInputType.text,
              ),
              const SizedBox(height: 32),
              PrimaryButton(
                text: loc?.loginButton ?? 'Login',
                isLoading: authState.isLoading,
                onPressed: _handleLogin,
              ),
              const SizedBox(height: 16),
              OutlinedButton.icon(
                style: OutlinedButton.styleFrom(
                  minimumSize: const Size(double.infinity, 56),
                  padding: const EdgeInsets.symmetric(vertical: 16),
                  shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
                  side: const BorderSide(color: AppColors.surfaceHighlight),
                  foregroundColor: AppColors.textPrimary,
                ),
                onPressed: _handleGoogleLogin,
                icon: const Icon(Icons.g_mobiledata, size: 28),
                label: Text(loc?.signinWithGoogle ?? 'Sign in with Google', style: const TextStyle(fontSize: 16, fontWeight: FontWeight.bold, fontFamily: 'Inter')),
              ),
              const SizedBox(height: 24),
              Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Text(loc?.noAccount ?? "Don't have an account? ", style: AppTextStyles.body2),
                  GestureDetector(
                    onTap: () {
                      Navigator.push(
                        context,
                        MaterialPageRoute(builder: (_) => const RegisterScreen()),
                      );
                    },
                    child: Text(
                      loc?.signUp ?? 'Sign Up',
                      style: AppTextStyles.body2.copyWith(
                        color: AppColors.primary,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                  ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }
}
