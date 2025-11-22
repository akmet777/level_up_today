import 'package:flutter/material.dart';
import 'package:flutter_glow/flutter_glow.dart';
import 'package:gap/gap.dart';

class AuthHeader extends StatelessWidget {
  final String subtitle;

  const AuthHeader({
    super.key,
    required this.subtitle,
  });

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        Image.asset(
          "assets/pictures/login.png",
          height: 120,
        ),
        const Gap(16),
        const GlowText(
          "Level Up Today",
          glowColor: Colors.blue,
          style: TextStyle(
            fontSize: 28,
            fontWeight: FontWeight.bold,
            color: Colors.white,
          ),
        ),
        const Gap(8),
        Text(
          subtitle,
          style: TextStyle(
            color: Colors.blue.shade200,
            fontSize: 16,
          ),
        ),
      ],
    );
  }
}
