import 'package:flutter/material.dart';
import 'package:flutter_animate/flutter_animate.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:health_tracker_app/core/constants/app_constants.dart';
import 'package:health_tracker_app/core/utils/extensions.dart';
import 'package:health_tracker_app/features/auth/presentation/widgets/Animated_text_field.dart';
import 'package:health_tracker_app/features/auth/presentation/widgets/animated_button.dart';
import '../providers/auth_providers.dart';

class LoginScreen extends ConsumerStatefulWidget {
  const LoginScreen({super.key});

  @override
  ConsumerState<LoginScreen> createState() => _LoginScreenState();
}

class _LoginScreenState extends ConsumerState<LoginScreen> {
  final _formKey = GlobalKey<FormState>();
  final _emailController = TextEditingController();
  final _passwordController = TextEditingController();

  @override
  void dispose() {
    _emailController.dispose();
    _passwordController.dispose();
    super.dispose();
  }

  Future<void> _signIn() async {
    if (_formKey.currentState!.validate()) {
      await ref
          .read(authNotifierProvider.notifier)
          .signIn(
            email: _emailController.text,
            password: _passwordController.text,
          );
      final state = ref.read(authNotifierProvider);
      if (state.error == null && state.user != null) {
        if (mounted) context.go('/dashboard');
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final state = ref.watch(authNotifierProvider);
    return Scaffold(
      appBar: AppBar(title: const Text('Login')),
      body: Padding(
        padding: const EdgeInsets.all(16.0),
        child: Form(
          key: _formKey,
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Text(
                AppConstants.appName,
                style: Theme.of(context).textTheme.headlineSmall,
              ).animate(
                delay: AppConstants.fastAnimation,
                effects: const [FadeEffect()],
              ),
              const SizedBox(height: 32),
              AnimatedTextField(
                controller: _emailController,
                label: 'Email',
                validator: (value) {
                  if (value == null || value.isEmpty) return 'Enter email';
                  if (!value.isValidEmail) return 'Invalid email';
                  return null;
                },
              ),
              const SizedBox(height: 16),
              AnimatedTextField(
                controller: _passwordController,
                label: 'Password',
                obscureText: true,
                validator: (value) {
                  if (value == null || value.isEmpty) return 'Enter password';
                  if (value.length < 6) return 'Password too short';
                  return null;
                },
              ),
              const SizedBox(height: 24),
              AnimatedButton(
                onPressed: _signIn,
                label: 'Sign In',
                isLoading: state.isLoading,
              ),
              if (state.error != null) ...[
                const SizedBox(height: 16),
                Text(
                  state.error!,
                  style: TextStyle(color: Theme.of(context).colorScheme.error),
                ).animate(
                  effects: const [
                    FadeEffect(duration: Duration(milliseconds: 300)),
                  ],
                ),
              ],
              TextButton(
                onPressed: () =>
                    context.go('/auth/signup'), // Placeholder route
                child: const Text('Don\'t have an account? Sign Up'),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
