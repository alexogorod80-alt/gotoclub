import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../providers/app_provider.dart';
import '../theme/app_colors.dart';
import '../widgets/shadcn/button.dart';
import '../widgets/shadcn/card.dart';
import '../widgets/shadcn/input.dart';

class AuthPage extends StatefulWidget {
  const AuthPage({super.key});

  @override
  State<AuthPage> createState() => _AuthPageState();
}

class _AuthPageState extends State<AuthPage> {
  final _emailController = TextEditingController();
  final _passwordController = TextEditingController();
  final _firstNameController = TextEditingController();
  final _lastNameController = TextEditingController();
  bool _isLogin = true;
  bool _isLoading = false;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Center(
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(24),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              const Icon(Icons.nightlife, size: 64, color: AppColors.primary),
              const SizedBox(height: 16),
              const Text(
                "Watch The Party",
                style: TextStyle(
                    fontSize: 32,
                    fontWeight: FontWeight.bold,
                    letterSpacing: -1),
              ),
              const SizedBox(height: 8),
              Text(
                _isLogin ? "С возвращением!" : "Создайте аккаунт",
                style: const TextStyle(color: AppColors.mutedForeground),
              ),
              const SizedBox(height: 32),
              ShadcnCard(
                padding: const EdgeInsets.all(24),
                child: Column(
                  children: [
                    if (!_isLogin) ...[
                      ShadcnInput(
                        controller: _firstNameController,
                        label: "Имя",
                        hintText: "Иван",
                      ),
                      const SizedBox(height: 16),
                      ShadcnInput(
                        controller: _lastNameController,
                        label: "Фамилия",
                        hintText: "Иванов",
                      ),
                      const SizedBox(height: 16),
                    ],
                    ShadcnInput(
                      controller: _emailController,
                      label: "Email",
                      hintText: "example@mail.com",
                      keyboardType: TextInputType.emailAddress,
                    ),
                    const SizedBox(height: 16),
                    ShadcnInput(
                      controller: _passwordController,
                      label: "Пароль",
                      hintText: "••••••••",
                      obscureText: true,
                    ),
                    const SizedBox(height: 24),
                    ShadcnButton(
                      isLoading: _isLoading,
                      onPressed: _handleSubmit,
                      child: Text(_isLogin ? "Войти" : "Зарегистрироваться"),
                    ),
                    const SizedBox(height: 16),
                    TextButton(
                      onPressed: () => setState(() => _isLogin = !_isLogin),
                      child: Text(
                        _isLogin
                            ? "Нет аккаунта? Создать"
                            : "Уже есть аккаунт? Войти",
                        style:
                            const TextStyle(color: AppColors.mutedForeground),
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Future<void> _handleSubmit() async {
    setState(() => _isLoading = true);
    final app = context.read<AppProvider>();
    try {
      if (_isLogin) {
        await app.signIn(_emailController.text, _passwordController.text);
      } else {
        await app.signUp(
          _emailController.text,
          _passwordController.text,
          _firstNameController.text,
          _lastNameController.text,
          'visitor',
        );
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
              content: Text(e.toString()),
              backgroundColor: AppColors.destructive),
        );
      }
    } finally {
      if (mounted) setState(() => _isLoading = false);
    }
  }
}
