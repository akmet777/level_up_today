import 'package:flutter/material.dart';
import 'package:gap/gap.dart';

class StreakDisplay extends StatelessWidget {
  final int streak;

  const StreakDisplay({
    super.key,
    required this.streak,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
      decoration: BoxDecoration(
        color: Colors.blue.withValues(alpha: 0.15),
        borderRadius: BorderRadius.circular(15),
      ),
      child: Row(
        children: [
          Icon(
            Icons.local_fire_department_rounded,
            color: Colors.orange.shade400,
            size: 28,
          ),
          const Gap(12),
          Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const Text(
                'Current Streak',
                style: TextStyle(
                  color: Colors.white70,
                  fontSize: 12,
                ),
              ),
              Text(
                '$streak days',
                style: const TextStyle(
                  color: Colors.white,
                  fontSize: 18,
                  fontWeight: FontWeight.bold,
                ),
              ),
            ],
          ),
          const Spacer(),
          _buildStreakVisualization(),
        ],
      ),
    );
  }

  Widget _buildStreakVisualization() {
    return Row(
      children: List.generate(
        7,
        (index) => Container(
          margin: const EdgeInsets.symmetric(horizontal: 2),
          height: 24,
          width: 4,
          decoration: BoxDecoration(
            color: index < streak % 7
                ? Colors.orange.shade400
                : Colors.grey.shade800,
            borderRadius: BorderRadius.circular(2),
          ),
        ),
      ),
    );
  }
}
