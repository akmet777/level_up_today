import 'package:flutter/material.dart';
import 'package:gap/gap.dart';
import 'package:the_system_app/components/auth/auth_background.dart';
import 'package:the_system_app/components/auth/auth_button.dart';
import 'package:the_system_app/components/auth/auth_header.dart';
import 'package:the_system_app/components/auth/auth_text_field.dart';
import 'package:the_system_app/components/error_toast.dart';
import 'package:the_system_app/pages/auth_page.dart';
import 'package:the_system_app/pages/login_page.dart';
import 'package:the_system_app/services/auth_service.dart';

class RegisterPage extends StatefulWidget {
  final VoidCallback showLoginPage;

  const RegisterPage({
    super.key,
    required this.showLoginPage,
  });

  @override
  State<RegisterPage> createState() => _RegisterPageState();
}

class _RegisterPageState extends State<RegisterPage> {
  final _emailController = TextEditingController();
  final _passwordController = TextEditingController();
  final _confirmPasswordController = TextEditingController();
  bool _isLoading = false;

  @override
  void dispose() {
    _emailController.dispose();
    _passwordController.dispose();
    _confirmPasswordController.dispose();
    super.dispose();
  }

  Future<void> _register() async {
    if (_emailController.text.isEmpty || _passwordController.text.isEmpty) {
      errorToast("Please enter email and password");
      return;
    }

    if (_passwordController.text != _confirmPasswordController.text) {
      errorToast("Passwords don't match");
      return;
    }

    setState(() => _isLoading = true);

    try {
      await AuthService.sendVerificationEmail();

      if (mounted) {
        setState(() => _isLoading = false);
        _showSuccessMessage(); 
        Navigator.popAndPushNamed(context, '/auth');
      }
    } catch (e) {
      if (mounted) {
        setState(() => _isLoading = false);
        errorToast(e.toString());
      }
    }
  }

  void _showSuccessMessage() {
    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(
        content: Text(
          'Registration successful! Please verify your email before logging in.',
        ),
        backgroundColor: Colors.green,
        duration: Duration(seconds: 5),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color.fromARGB(255, 5, 13, 59),
      body: SafeArea(
        child: Stack(
          children: [
            const AuthBackground(),
            SingleChildScrollView(
              child: Padding(
                padding: const EdgeInsets.all(24.0),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.center,
                  children: [
                    const Gap(40),
                    const AuthHeader(
                      subtitle: "Create an account to start your journey",
                    ),
                    const Gap(40),
                    AuthTextField(
                      controller: _emailController,
                      hintText: "Email",
                      icon: Icons.email_outlined,
                      keyboardType: TextInputType.emailAddress,
                    ),
                    const Gap(16),
                    AuthTextField(
                      controller: _passwordController,
                      hintText: "Password",
                      icon: Icons.lock_outline,
                      isPassword: true,
                    ),
                    const Gap(16),
                    AuthTextField(
                      controller: _confirmPasswordController,
                      hintText: "Confirm Password",
                      icon: Icons.lock_outline,
                      isPassword: true,
                    ),
                    const Gap(32),
                    AuthButton(
                      text: 'REGISTER',
                      onPressed: _register,
                      isLoading: _isLoading,
                    ),
                    const Gap(30),
                    _buildLoginLink(),
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildLoginLink() {
    return Row(
      mainAxisAlignment: MainAxisAlignment.center,
      children: [
        Text(
          "Already have an account?",
          style: TextStyle(color: Colors.white.withOpacity(0.8)),
        ),
        const Gap(4),
        GestureDetector(
          onTap: widget.showLoginPage,
          child: const Text(
            "Login here",
            style: TextStyle(
              color: Colors.blue,
              fontWeight: FontWeight.bold,
            ),
          ),
        ),
      ],
    );
  }
}
