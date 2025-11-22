import 'package:flutter/material.dart';
import 'package:flutter_glow/flutter_glow.dart';
import 'package:gap/gap.dart';

class QuoteCard extends StatelessWidget {
  final Map<String, String> quote;

  const QuoteCard({Key? key, required this.quote}) : super(key: key);

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: Colors.white.withOpacity(0.05),
        borderRadius: BorderRadius.circular(20),
        border: Border.all(
          color: Colors.blue.withOpacity(0.2),
          width: 1,
        ),
      ),
      child: Column(
        children: [
          GlowText(
            quote['quote']!,
            textAlign: TextAlign.center,
            style: const TextStyle(
              color: Colors.white,
              fontSize: 18,
              fontWeight: FontWeight.w500,
              height: 1.5,
            ),
            glowColor: Colors.blue.withOpacity(0.5),
            blurRadius: 5,
          ),
          const Gap(10),
          Align(
            alignment: Alignment.centerRight,
            child: Text(
              '- ${quote['author']}',
              style: TextStyle(
                color: Colors.blue.shade300,
                fontSize: 14,
                fontStyle: FontStyle.italic,
              ),
            ),
          ),
        ],
      ),
    );
  }
}
