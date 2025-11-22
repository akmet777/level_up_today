import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';
import 'package:flutter_glow/flutter_glow.dart';
import 'package:gap/gap.dart';
import 'package:the_system_app/components/auth/auth_button.dart';
import 'package:the_system_app/components/common/background_decorator.dart';
import 'package:the_system_app/components/error_toast.dart';

class VerificationRequiredPage extends StatefulWidget {
  const VerificationRequiredPage({Key? key}) : super(key: key);

  @override
  State<VerificationRequiredPage> createState() =>
      _VerificationRequiredPageState();
}

class _VerificationRequiredPageState extends State<VerificationRequiredPage> {
  bool _isLoading = false;
  bool _emailSent = false;

  Future<void> _checkVerification() async {
    if (!mounted) return;

    setState(() => _isLoading = true);

    try {
      final user = FirebaseAuth.instance.currentUser;
      if (user == null) return;

      await user.reload();
      final updatedUser = FirebaseAuth.instance.currentUser;

      if (updatedUser?.emailVerified ?? false) {
        if (!mounted) return;

        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text('Email verified! Redirecting...'),
            backgroundColor: Colors.green,
          ),
        );

        await FirebaseAuth.instance.signOut();
        await FirebaseAuth.instance
            .signInWithEmailAndPassword(
              email: updatedUser!.email!,
              password: '',
            )
            .catchError((_) {});
      } else {
        if (!mounted) return;

        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text('Email not verified yet. Please check your inbox.'),
            backgroundColor: Colors.orange,
          ),
        );
      }
    } catch (e) {
      if (!mounted) return;
      errorToast('Error checking verification status');
    } finally {
      if (mounted) {
        setState(() => _isLoading = false);
      }
    }
  }

  Future<void> _resendVerificationEmail() async {
    if (!mounted) return;

    setState(() => _isLoading = true);

    try {
      final user = FirebaseAuth.instance.currentUser;
      if (user == null) return;

      await user.sendEmailVerification();

      if (!mounted) return;

      setState(() => _emailSent = true);
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Verification email sent! Please check your inbox.'),
          backgroundColor: Colors.green,
        ),
      );
    } catch (e) {
      if (!mounted) return;
      errorToast('Failed to send verification email');
    } finally {
      if (mounted) {
        setState(() => _isLoading = false);
      }
    }
  }

  Future<void> _signOut() async {
    try {
      await FirebaseAuth.instance.signOut();
    } catch (e) {
      if (mounted) {
        errorToast('Failed to sign out');
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color.fromARGB(255, 5, 13, 59),
      body: BackgroundDecorator(
        child: SafeArea(
          child: SingleChildScrollView(
            child: Padding(
              padding: const EdgeInsets.all(24.0),
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  const Gap(60),
                  _buildEmailIcon(),
                  const Gap(40),
                  _buildTitle(),
                  const Gap(20),
                  _buildEmailInfo(),
                  const Gap(40),
                  _buildActionButtons(),
                  const Gap(40),
                  _buildSignOutButton(),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildEmailIcon() {
    return Container(
      padding: const EdgeInsets.all(25),
      decoration: BoxDecoration(
        color: Colors.amber.withValues(alpha: 0.2),
        shape: BoxShape.circle,
        boxShadow: [
          BoxShadow(
            color: Colors.amber.withValues(alpha: 0.3),
            blurRadius: 20,
            spreadRadius: 5,
          ),
        ],
      ),
      child: Icon(
        Icons.mark_email_unread_rounded,
        size: 70,
        color: Colors.amber.shade300,
      ),
    );
  }

  Widget _buildTitle() {
    return GlowText(
      'Verify Your Email',
      style: const TextStyle(
        fontSize: 30,
        fontWeight: FontWeight.bold,
        color: Colors.white,
      ),
      glowColor: Colors.blue.withOpacity(0.5),
      blurRadius: 10,
    );
  }

  Widget _buildEmailInfo() {
    return Container(
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: Colors.white.withOpacity(0.1),
        borderRadius: BorderRadius.circular(16),
        border: Border.all(
          color: Colors.blue.withOpacity(0.3),
          width: 1,
        ),
      ),
      child: Column(
        children: [
          Text(
            'We\'ve sent a verification email to:',
            textAlign: TextAlign.center,
            style: TextStyle(
              fontSize: 16,
              color: Colors.white.withOpacity(0.8),
            ),
          ),
          const Gap(10),
          GlowText(
            FirebaseAuth.instance.currentUser?.email ?? '',
            textAlign: TextAlign.center,
            style: TextStyle(
              fontSize: 18,
              fontWeight: FontWeight.bold,
              color: Colors.blue.shade200,
            ),
            glowColor: Colors.blue.withOpacity(0.5),
            blurRadius: 5,
          ),
          const Gap(15),
          Text(
            'Please check your inbox and click the verification link to continue.',
            textAlign: TextAlign.center,
            style: TextStyle(
              fontSize: 16,
              color: Colors.white.withOpacity(0.8),
              height: 1.5,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildActionButtons() {
    return Column(
      children: [
        AuthButton(
          text: 'I\'VE VERIFIED MY EMAIL',
          onPressed: _checkVerification,
          isLoading: _isLoading,
        ),
        const Gap(20),
        AuthButton(
          text: 'RESEND VERIFICATION EMAIL',
          onPressed: _resendVerificationEmail,
          isLoading: _isLoading,
          isOutlined: true,
        ),
      ],
    );
  }

  Widget _buildSignOutButton() {
    return TextButton.icon(
      onPressed: _signOut,
      icon: Icon(
        Icons.logout_rounded,
        color: Colors.white.withOpacity(0.7),
        size: 16,
      ),
      label: Text(
        'Return to Login',
        style: TextStyle(
          color: Colors.white.withOpacity(0.7),
          fontSize: 16,
        ),
      ),
    );
  }
}
