import 'package:flutter/material.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter_glow/flutter_glow.dart';
import 'package:gap/gap.dart';
import 'package:the_system_app/services/task_generator.dart';
import 'package:the_system_app/pages/home_page.dart';

class TaskGenerationPage extends StatefulWidget {
  const TaskGenerationPage({super.key, required this.goal});
  final String goal;

  @override
  State<TaskGenerationPage> createState() => _TaskGenerationPageState();
}

class _TaskGenerationPageState extends State<TaskGenerationPage>
    with SingleTickerProviderStateMixin {
  String _statusMessage = 'Initializing System...';
  bool _isError = false;

  // Animation controllers
  late AnimationController _animationController;
  late Animation<double> _fadeAnimation;
  late Animation<double> _pulseAnimation;

  @override
  void initState() {
    super.initState();

    // Initialize animations
    _animationController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 2000),
    )..repeat(reverse: true);

    _fadeAnimation = Tween<double>(begin: 0.0, end: 1.0).animate(
      CurvedAnimation(
        parent: _animationController,
        curve: const Interval(0.0, 0.5, curve: Curves.easeIn),
      ),
    );

    _pulseAnimation = Tween<double>(begin: 0.9, end: 1.1).animate(
      CurvedAnimation(
        parent: _animationController,
        curve: Curves.easeInOut,
      ),
    );

    _startTaskGeneration();
  }

  @override
  void dispose() {
    _animationController.dispose();
    super.dispose();
  }

  Future<void> _startTaskGeneration() async {
    try {
      final user = FirebaseAuth.instance.currentUser;
      if (user == null) return;

      // Simulate loading states with delays for better UX
      await Future.delayed(const Duration(seconds: 2));
      if (!mounted) return;
      setState(() => _statusMessage = 'Analyzing your goal...');

      // Get user's current level from Firestore
      final userDoc = await FirebaseFirestore.instance
          .collection('users')
          .doc(user.uid)
          .get();

      final userLevel = userDoc.data()?['level'] ?? 1;

      await Future.delayed(const Duration(seconds: 2));
      if (!mounted) return;
      setState(() => _statusMessage = 'Generating optimal tasks...');

      // Generate tasks using TaskGenerator service with user's current level
      await TaskGenerator.generateDailyTasks(
        userId: user.uid,
        goal: widget.goal,
        userLevel: userLevel,
      );

      await Future.delayed(const Duration(seconds: 1));
      if (!mounted) return;
      setState(() => _statusMessage = 'Tasks Generated Successfully!');

      // Navigate to HomePage after brief delay
      await Future.delayed(const Duration(seconds: 1));
      if (mounted) {
        Navigator.pushReplacement(
          context,
          PageRouteBuilder(
            pageBuilder: (context, animation, secondaryAnimation) => HomePage(),
            transitionsBuilder:
                (context, animation, secondaryAnimation, child) {
              return FadeTransition(opacity: animation, child: child);
            },
            transitionDuration: const Duration(milliseconds: 500),
          ),
        );
      }
    } catch (e) {
      if (mounted) {
        setState(() {
          _isError = true;
          _statusMessage = 'Error generating tasks';
        });
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color.fromARGB(255, 5, 13, 59),
      body: Stack(
        children: [
          // Background elements
          Positioned(
            top: -100,
            right: -100,
            child: Container(
              width: 200,
              height: 200,
              decoration: BoxDecoration(
                color: Colors.blue.withOpacity(0.1),
                shape: BoxShape.circle,
              ),
            ),
          ),
          Positioned(
            bottom: -150,
            left: -150,
            child: Container(
              width: 300,
              height: 300,
              decoration: BoxDecoration(
                color: Colors.purple.withOpacity(0.1),
                shape: BoxShape.circle,
              ),
            ),
          ),

          // Animated stars/particles
          ...List.generate(
            40,
            (index) => Positioned(
              left: (index * 15) % MediaQuery.of(context).size.width,
              top: (index * 20) % MediaQuery.of(context).size.height,
              child: TweenAnimationBuilder<double>(
                tween: Tween(begin: 0.0, end: 1.0),
                duration: Duration(milliseconds: 1000 + (index * 100)),
                builder: (context, value, child) {
                  return Opacity(
                    opacity: value * 0.6,
                    child: Container(
                      width: 2 + (index % 3),
                      height: 2 + (index % 3),
                      decoration: BoxDecoration(
                        color: Colors.white,
                        borderRadius: BorderRadius.circular(2),
                      ),
                    ),
                  );
                },
              ),
            ),
          ),

          // Main content
          SafeArea(
            child: Center(
              child: Padding(
                padding: const EdgeInsets.all(30.0),
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    // Animated System Icon
                    AnimatedBuilder(
                      animation: _pulseAnimation,
                      builder: (context, child) {
                        return Transform.scale(
                          scale: _pulseAnimation.value,
                          child: Container(
                            padding: const EdgeInsets.all(20),
                            decoration: BoxDecoration(
                              shape: BoxShape.circle,
                              color: Colors.blue.withOpacity(0.1),
                              boxShadow: [
                                BoxShadow(
                                  color: Colors.blue.withOpacity(0.3),
                                  blurRadius: 25,
                                  spreadRadius: 5,
                                ),
                              ],
                            ),
                            child: Image.asset(
                              'assets/pictures/tank.webp',
                              height: 100,
                              width: 100,
                              fit: BoxFit.contain,
                            ),
                          ),
                        );
                      },
                    ),

                    const Gap(50),

                    // Loading Animation
                    if (!_isError) ...[
                      SizedBox(
                        width: 60,
                        height: 60,
                        child: Stack(
                          alignment: Alignment.center,
                          children: [
                            // Outer ring
                            TweenAnimationBuilder<double>(
                              tween: Tween(begin: 0, end: 2 * 3.14),
                              duration: const Duration(seconds: 2),
                              builder: (context, value, child) {
                                return CircularProgressIndicator(
                                  value: null,
                                  strokeWidth: 4,
                                  valueColor: AlwaysStoppedAnimation<Color>(
                                    Colors.blue.shade400,
                                  ),
                                );
                              },
                            ),

                            // Inner ring
                            TweenAnimationBuilder<double>(
                              tween: Tween(begin: 0, end: 2 * 3.14),
                              duration: const Duration(seconds: 3),
                              builder: (context, value, child) {
                                return SizedBox(
                                  width: 40,
                                  height: 40,
                                  child: CircularProgressIndicator(
                                    value: null,
                                    strokeWidth: 3,
                                    valueColor: AlwaysStoppedAnimation<Color>(
                                      Colors.indigo.shade300,
                                    ),
                                  ),
                                );
                              },
                            ),
                          ],
                        ),
                      ),
                      const Gap(40),
                    ],

                    // Status Message with glow effect
                    AnimatedBuilder(
                        animation: _fadeAnimation,
                        builder: (context, child) {
                          return Opacity(
                            opacity: 0.7 + (_fadeAnimation.value * 0.3),
                            child: GlowText(
                              _statusMessage,
                              glowColor: Colors.blue.withOpacity(0.6),
                              blurRadius: 15,
                              style: const TextStyle(
                                color: Colors.white,
                                fontSize: 24,
                                fontWeight: FontWeight.bold,
                              ),
                            ),
                          );
                        }),

                    const Gap(10),

                    // Subtitle text
                    Opacity(
                      opacity: 0.7,
                      child: Text(
                        "Your personalized tasks are being prepared",
                        textAlign: TextAlign.center,
                        style: TextStyle(
                          color: Colors.blue.shade200,
                          fontSize: 14,
                        ),
                      ),
                    ),

                    // Error Retry Button
                    if (_isError) ...[
                      const Gap(30),
                      GestureDetector(
                        onTap: () {
                          setState(() {
                            _isError = false;
                            _statusMessage = 'Initializing System...';
                          });
                          _startTaskGeneration();
                        },
                        child: Container(
                          padding: const EdgeInsets.symmetric(
                              horizontal: 24, vertical: 12),
                          decoration: BoxDecoration(
                            gradient: LinearGradient(
                              colors: [
                                Colors.blue.shade700,
                                Colors.indigo.shade900
                              ],
                            ),
                            borderRadius: BorderRadius.circular(16),
                            boxShadow: [
                              BoxShadow(
                                color: Colors.blue.shade900.withOpacity(0.5),
                                blurRadius: 10,
                                offset: const Offset(0, 5),
                              ),
                            ],
                          ),
                          child: const Text(
                            'RETRY',
                            style: TextStyle(
                              color: Colors.white,
                              fontWeight: FontWeight.bold,
                              fontSize: 16,
                            ),
                          ),
                        ),
                      ),
                    ],
                  ],
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}
