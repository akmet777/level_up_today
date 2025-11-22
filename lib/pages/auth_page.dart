import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';
import 'package:the_system_app/pages/loading_page.dart';
import 'package:the_system_app/pages/login_or_register.dart';
import 'package:the_system_app/pages/verification_required_page.dart';

class AuthPage extends StatelessWidget {
  const AuthPage({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: StreamBuilder<User?>(
        stream: FirebaseAuth.instance.authStateChanges(),
        builder: (context, snapshot) {
          if (snapshot.hasData) {
            final user = snapshot.data!;

            if (!user.emailVerified) {
              return VerificationRequiredPage();
            }

            return LoadingPage();
          } else {
            return const LoginOrRegister();
          }
        },
      ),
    );
  }
}
