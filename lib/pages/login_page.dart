// ignore_for_file: must_be_immutable

import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';
import 'package:gap/gap.dart';
import 'package:the_system_app/components/error_toast.dart';

import 'package:the_system_app/pages/forgot_password_page.dart';
import 'package:the_system_app/components/auth/auth_background.dart';
import 'package:the_system_app/components/auth/auth_button.dart';
import 'package:the_system_app/components/auth/auth_header.dart';
import 'package:the_system_app/components/auth/auth_text_field.dart';
import 'package:the_system_app/services/auth_service.dart';

class LoginPage extends StatefulWidget {
  final VoidCallback showRegisterPage;

  const LoginPage({
    super.key,
    required this.showRegisterPage,
  });

  @override
  State<LoginPage> createState() => _LoginPageState();
}

class _LoginPageState extends State<LoginPage> {
  final _emailController = TextEditingController();
  final _passwordController = TextEditingController();
  bool _isLoading = false;

  @override
  void dispose() {
    _emailController.dispose();
    _passwordController.dispose();
    super.dispose();
  }

  Future<void> _signIn() async {
    if (_emailController.text.isEmpty || _passwordController.text.isEmpty) {
      errorToast("Please enter both email and password");
      return;
    }

    setState(() => _isLoading = true);

    try {
      if (!AuthService.isEmailVerified()) {
        await AuthService.signOut();
        if (mounted) {
          setState(() => _isLoading = false);
          _showVerificationRequiredDialog();
        }
      }
    } catch (e) {
      if (mounted) {
        setState(() => _isLoading = false);
        _handleAuthError(e);
      }
    }
  }

  void _handleAuthError(dynamic e) {
    if (e is FirebaseAuthException) {
      switch (e.code) {
        case 'invalid-email':
          errorToast("Please enter a valid email");
          break;
        case 'invalid-credential':
          errorToast("The email or password is wrong");
          break;
        default:
          errorToast(e.message ?? "Login failed");
      }
    }
  }

  // Add this method to show verification dialog
  void _showVerificationRequiredDialog() {
    showDialog(
      context: context,
      builder: (context) => Dialog(
        backgroundColor: Colors.transparent,
        child: Container(
          padding: const EdgeInsets.all(24),
          decoration: BoxDecoration(
            color: const Color.fromARGB(255, 5, 13, 59),
            borderRadius: BorderRadius.circular(20),
            boxShadow: [
              BoxShadow(
                color: Colors.blue.withOpacity(0.5),
                blurRadius: 15,
                spreadRadius: 2,
              ),
            ],
            border: Border.all(
              color: Colors.blue.withOpacity(0.3),
              width: 2,
            ),
          ),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              const Icon(
                Icons.mark_email_unread,
                size: 60,
                color: Colors.amber,
              ),
              const Gap(20),
              const Text(
                'Email Not Verified',
                style: TextStyle(
                  fontSize: 24,
                  fontWeight: FontWeight.bold,
                  color: Colors.white,
                ),
              ),
              const Gap(15),
              Text(
                'Please check your inbox and verify your email address before logging in.',
                textAlign: TextAlign.center,
                style: TextStyle(
                  fontSize: 16,
                  color: Colors.white.withValues(alpha: 0.8),
                ),
              ),
              const Gap(20),
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                children: [
                  // Send again button
                  TextButton(
                    onPressed: () => _resendVerificationEmail(),
                    child: Text(
                      'Resend Email',
                      style: TextStyle(
                        color: Colors.blue.shade300,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                  ),

                  // OK button
                  GestureDetector(
                    onTap: () => Navigator.pop(context),
                    child: Container(
                      padding: const EdgeInsets.symmetric(
                          horizontal: 24, vertical: 10),
                      decoration: BoxDecoration(
                        gradient: LinearGradient(
                          colors: [
                            Colors.blue.shade700,
                            Colors.indigo.shade900
                          ],
                        ),
                        borderRadius: BorderRadius.circular(16),
                      ),
                      child: const Text(
                        'OK',
                        style: TextStyle(
                          color: Colors.white,
                          fontWeight: FontWeight.bold,
                        ),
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

  // Add this method to resend verification email
  Future<void> _resendVerificationEmail() async {
    try {
      // Try to sign in first
      UserCredential userCredential =
          await FirebaseAuth.instance.signInWithEmailAndPassword(
        email: _emailController.text,
        password: _passwordController.text,
      );

      // Send verification email
      await userCredential.user!.sendEmailVerification();

      // Sign out again
      await FirebaseAuth.instance.signOut();

      // Show success message
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text('Verification email sent! Please check your inbox.'),
            backgroundColor: Colors.green,
          ),
        );

        // Close the dialog
        Navigator.pop(context);
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('Failed to send verification email: ${e.toString()}'),
            backgroundColor: Colors.red,
          ),
        );
      }
    }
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
                      subtitle: "Sign in to continue your journey",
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
                    const Gap(12),
                    _buildForgotPassword(),
                    const Gap(32),
                    AuthButton(
                      text: 'SIGN IN',
                      onPressed: _signIn,
                      isLoading: _isLoading,
                    ),
                    const Gap(30),
                    _buildRegisterLink(),
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildForgotPassword() {
    return Align(
      alignment: Alignment.centerRight,
      child: GestureDetector(
        onTap: () => Navigator.push(
          context,
          MaterialPageRoute(builder: (context) => ForgotPasswordPage()),
        ),
        child: Text(
          "Forgot Password?",
          style: TextStyle(color: Colors.blue.shade200),
        ),
      ),
    );
  }

  Widget _buildRegisterLink() {
    return Row(
      mainAxisAlignment: MainAxisAlignment.center,
      children: [
        Text(
          "Don't have an account?",
          style: TextStyle(color: Colors.white.withOpacity(0.8)),
        ),
        const Gap(4),
        GestureDetector(
          onTap: widget.showRegisterPage,
          child: const Text(
            "Register now",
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
