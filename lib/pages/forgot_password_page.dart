import 'package:flutter/material.dart';
import 'package:gap/gap.dart';
import 'package:flutter_glow/flutter_glow.dart';
import 'package:the_system_app/components/auth/auth_background.dart';
import 'package:the_system_app/components/auth/auth_button.dart';
import 'package:the_system_app/components/auth/auth_text_field.dart';
import 'package:the_system_app/components/error_toast.dart';
import 'package:the_system_app/services/auth_service.dart';
import 'package:toastification/toastification.dart';

class ForgotPasswordPage extends StatefulWidget {
  const ForgotPasswordPage({super.key});

  @override
  State<ForgotPasswordPage> createState() => _ForgotPasswordPageState();
}

class _ForgotPasswordPageState extends State<ForgotPasswordPage> {
  final _emailController = TextEditingController();
  bool _isLoading = false;

  @override
  void dispose() {
    _emailController.dispose();
    super.dispose();
  }

  Future<void> _sendResetEmail() async {
    if (_emailController.text.isEmpty) {
      errorToast("Please enter a valid email");
      return;
    }

    setState(() => _isLoading = true);

    try {
      await AuthService.resetPassword(_emailController.text);

      if (mounted) {
        toastification.show(
          style: ToastificationStyle.fillColored,
          type: ToastificationType.success,
          title: const Text("Password reset email has been sent"),
          autoCloseDuration: const Duration(seconds: 3),
        );
        Navigator.pop(context);
      }
    } catch (e) {
      if (mounted) {
        errorToast(e.toString());
      }
    } finally {
      if (mounted) {
        setState(() => _isLoading = false);
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color.fromARGB(255, 5, 13, 59),
      body: Stack(
        children: [
          const AuthBackground(),
          SafeArea(
            child: SingleChildScrollView(
              child: Padding(
                padding: const EdgeInsets.all(24.0),
                child: Column(
                  children: [
                    _buildBackButton(),
                    const Gap(30),
                    _buildTitle(),
                    const Gap(15),
                    _buildSubtitle(),
                    const Gap(40),
                    _buildEmailField(),
                    const Gap(40),
                    _buildSubmitButton(),
                  ],
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildBackButton() {
    return Align(
      alignment: Alignment.topLeft,
      child: IconButton(
        onPressed: () => Navigator.pop(context),
        icon: const Icon(
          Icons.arrow_back_ios,
          color: Colors.white,
        ),
      ),
    );
  }

  Widget _buildTitle() {
    return GlowText(
      "Reset Password",
      style: const TextStyle(
        fontSize: 28,
        fontWeight: FontWeight.bold,
        color: Colors.white,
      ),
      glowColor: Colors.blue.withOpacity(0.5),
      blurRadius: 8,
    );
  }

  Widget _buildSubtitle() {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 30),
      child: Text(
        "Enter your email address and we'll send you a link to reset your password",
        textAlign: TextAlign.center,
        style: TextStyle(
          fontSize: 14,
          color: Colors.white.withOpacity(0.7),
          height: 1.5,
        ),
      ),
    );
  }

  Widget _buildEmailField() {
    return AuthTextField(
      controller: _emailController,
      hintText: "Email",
      icon: Icons.email_outlined,
      keyboardType: TextInputType.emailAddress,
    );
  }

  Widget _buildSubmitButton() {
    return AuthButton(
      text: 'SEND RESET LINK',
      onPressed: _sendResetEmail,
      isLoading: _isLoading,
    );
  }
}
