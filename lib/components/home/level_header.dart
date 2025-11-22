import 'package:flutter/material.dart';
import 'package:flutter_glow/flutter_glow.dart';

class LevelHeader extends StatelessWidget {
  final int level;
  final String goal;
  final VoidCallback onSettingsTap;

  const LevelHeader({
    super.key,
    required this.level,
    required this.goal,
    required this.onSettingsTap,
  });

  @override
  Widget build(BuildContext context) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            GlowText(
              'Level $level',
              glowColor: Colors.blue,
              style: const TextStyle(
                color: Colors.white,
                fontSize: 28,
                fontWeight: FontWeight.bold,
              ),
            ),
            Text(
              goal,
              style: TextStyle(
                color: Colors.blue.shade200,
                fontSize: 14,
              ),
            ),
          ],
        ),
        _buildProfileButton(),
      ],
    );
  }

  Widget _buildProfileButton() {
    return GestureDetector(
      onTap: onSettingsTap,
      child: Container(
        decoration: BoxDecoration(
          color: Colors.blue.withValues(alpha: 0.2),
          shape: BoxShape.circle,
        ),
        padding: const EdgeInsets.all(8),
        child: Stack(
          alignment: Alignment.center,
          children: [
            const Icon(
              Icons.person_rounded,
              color: Colors.white,
              size: 24,
            ),
            Positioned(
              right: 0,
              bottom: 0,
              child: Container(
                width: 10,
                height: 10,
                decoration: BoxDecoration(
                  color: Colors.green,
                  shape: BoxShape.circle,
                  border: Border.all(
                    color: const Color.fromARGB(255, 5, 13, 59),
                    width: 1.5,
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
