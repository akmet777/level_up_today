import 'package:flutter/material.dart';
import 'package:gap/gap.dart';

class ExpProgress extends StatelessWidget {
  final int currentExp;
  final int requiredExp;
  final double progress;

  const ExpProgress({
    super.key,
    required this.currentExp,
    required this.requiredExp,
    required this.progress,
  });

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Text(
              'EXPERIENCE',
              style: TextStyle(
                color: Colors.blue.shade200,
                fontSize: 12,
                fontWeight: FontWeight.bold,
                letterSpacing: 1.2,
              ),
            ),
            Text(
              '$currentExp / $requiredExp XP',
              style: const TextStyle(
                color: Colors.white70,
                fontSize: 12,
                fontWeight: FontWeight.bold,
              ),
            ),
          ],
        ),
        const Gap(8),
        ClipRRect(
          borderRadius: BorderRadius.circular(10),
          child: LinearProgressIndicator(
            value: progress,
            backgroundColor: Colors.grey[850],
            valueColor: AlwaysStoppedAnimation<Color>(Colors.blue.shade400),
            minHeight: 12,
          ),
        ),
      ],
    );
  }
}
