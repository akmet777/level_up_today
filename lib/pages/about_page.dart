import 'package:flutter/material.dart';
import 'package:flutter_glow/flutter_glow.dart';
import 'package:gap/gap.dart';
import 'package:url_launcher/url_launcher.dart';

class AboutPage extends StatefulWidget {
  const AboutPage({super.key});

  @override
  State<AboutPage> createState() => _AboutPageState();
}

class _AboutPageState extends State<AboutPage>
    with SingleTickerProviderStateMixin {
  late AnimationController _controller;
  late Animation<double> _fadeInAnimation;
  late Animation<Offset> _slideAnimation;

  @override
  void initState() {
    super.initState();
    _controller = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 1500),
    );

    _fadeInAnimation = Tween<double>(begin: 0.0, end: 1.0).animate(
      CurvedAnimation(
        parent: _controller,
        curve: const Interval(0.0, 0.6, curve: Curves.easeOut),
      ),
    );

    _slideAnimation = Tween<Offset>(
      begin: const Offset(0, 0.5),
      end: Offset.zero,
    ).animate(
      CurvedAnimation(
        parent: _controller,
        curve: const Interval(0.2, 0.7, curve: Curves.easeOutCubic),
      ),
    );

    _controller.forward();
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  void _launchYouTube() async {
    final Uri url = Uri.parse(
        'https://youtube.com/@akmetdev'); // Replace with your actual YouTube channel
    if (await canLaunchUrl(url)) {
      await launchUrl(url);
    } else {
      debugPrint('Could not launch $url');
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color.fromARGB(255, 5, 13, 59),
      extendBodyBehindAppBar: true,
      appBar: AppBar(
        backgroundColor: Colors.transparent,
        elevation: 0,
        title: AnimatedOpacity(
          opacity: _fadeInAnimation.value,
          duration: const Duration(milliseconds: 500),
          child: GlowText(
            'About',
            glowColor: Colors.blue,
            style: const TextStyle(
              color: Colors.white,
              fontWeight: FontWeight.bold,
            ),
          ),
        ),
        leading: IconButton(
          icon: const Icon(Icons.arrow_back_ios_new, color: Colors.white),
          onPressed: () => Navigator.pop(context),
        ),
      ),
      body: Stack(
        children: [
          // Animated background elements
          Positioned.fill(
            child: FadeTransition(
              opacity: _fadeInAnimation,
              child: Stack(
                children: [
                  // Star field
                  ...List.generate(
                    30,
                    (index) => Positioned(
                      left: (index * 13) % MediaQuery.of(context).size.width,
                      top: (index * 17) % MediaQuery.of(context).size.height,
                      child: TweenAnimationBuilder<double>(
                        tween: Tween(begin: 0.1, end: 0.8),
                        duration:
                            Duration(milliseconds: 1000 + (index * 100) % 2000),
                        builder: (context, value, child) {
                          return Container(
                            width: 3 + (index % 3),
                            height: 3 + (index % 3),
                            decoration: BoxDecoration(
                              color: Colors.white.withOpacity(value),
                              shape: BoxShape.circle,
                            ),
                          );
                        },
                      ),
                    ),
                  ),

                  // Animated gradient circles
                  Positioned(
                    top: -150,
                    right: -150,
                    child: TweenAnimationBuilder(
                      tween: Tween<double>(begin: 0.7, end: 1.0),
                      duration: const Duration(seconds: 4),
                      curve: Curves.easeInOut,
                      builder: (context, value, child) {
                        return Transform.scale(
                          scale: value,
                          child: Container(
                            width: 300,
                            height: 300,
                            decoration: BoxDecoration(
                              gradient: RadialGradient(
                                colors: [
                                  Colors.blue.withOpacity(0.3),
                                  Colors.transparent,
                                ],
                              ),
                              shape: BoxShape.circle,
                            ),
                          ),
                        );
                      },
                    ),
                  ),

                  Positioned(
                    bottom: -100,
                    left: -100,
                    child: TweenAnimationBuilder(
                      tween: Tween<double>(begin: 0.7, end: 1.0),
                      duration: const Duration(seconds: 3),
                      curve: Curves.easeInOut,
                      builder: (context, value, child) {
                        return Transform.scale(
                          scale: value,
                          child: Container(
                            width: 250,
                            height: 250,
                            decoration: BoxDecoration(
                              gradient: RadialGradient(
                                colors: [
                                  Colors.purple.withOpacity(0.3),
                                  Colors.transparent,
                                ],
                              ),
                              shape: BoxShape.circle,
                            ),
                          ),
                        );
                      },
                    ),
                  ),
                ],
              ),
            ),
          ),

          // Main content
          SingleChildScrollView(
            child: Padding(
              padding: const EdgeInsets.fromLTRB(24, 100, 24, 24),
              child: SlideTransition(
                position: _slideAnimation,
                child: FadeTransition(
                  opacity: _fadeInAnimation,
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.center,
                    children: [
                      // Animated logo
                      Hero(
                        tag: 'app_logo',
                        child: Container(
                          width: 120,
                          height: 120,
                          decoration: BoxDecoration(
                            color: Colors.blue.withOpacity(0.1),
                            shape: BoxShape.circle,
                            boxShadow: [
                              BoxShadow(
                                color: Colors.blue.withOpacity(0.3),
                                blurRadius: 20,
                                spreadRadius: 5,
                              ),
                            ],
                          ),
                          child: Padding(
                            padding: const EdgeInsets.all(15.0),
                            child: TweenAnimationBuilder(
                              tween: Tween<double>(begin: 0.0, end: 1.0),
                              duration: const Duration(seconds: 1),
                              builder: (context, value, child) {
                                return Transform.rotate(
                                  angle:
                                      value * 6.28, // 2π radians = 360 degrees
                                  child: Image.asset(
                                    "assets/pictures/login.png",
                                    fit: BoxFit.contain,
                                  ),
                                );
                              },
                            ),
                          ),
                        ),
                      ),
                      const Gap(20),

                      // Animated app name with stronger glow
                      GlowText(
                        'LevelUpToday',
                        glowColor: Colors.blue,
                        style: const TextStyle(
                          fontSize: 32,
                          fontWeight: FontWeight.bold,
                          color: Colors.white,
                        ),
                        blurRadius: 10,
                      ),

                      const Gap(8),

                      // Version with fade in
                      TweenAnimationBuilder<double>(
                        tween: Tween(begin: 0.0, end: 1.0),
                        duration: const Duration(milliseconds: 800),
                        builder: (context, value, child) {
                          return Opacity(
                            opacity: value,
                            child: Text(
                              "Version 1.0.0",
                              style: TextStyle(
                                color: Colors.blue.shade200,
                                fontSize: 16,
                              ),
                            ),
                          );
                        },
                      ),

                      const Gap(30),

                      // Animated description card with glowing elements
                      TweenAnimationBuilder<double>(
                        tween: Tween(begin: 0.0, end: 1.0),
                        duration: const Duration(milliseconds: 1200),
                        curve: Curves.easeOutQuint,
                        builder: (context, value, child) {
                          return Transform.scale(
                            scale: value,
                            child: Container(
                              padding: const EdgeInsets.all(24),
                              decoration: BoxDecoration(
                                borderRadius: BorderRadius.circular(20),
                                gradient: LinearGradient(
                                  begin: Alignment.topLeft,
                                  end: Alignment.bottomRight,
                                  colors: [
                                    Colors.blue.shade900.withOpacity(0.6),
                                    Colors.indigo.shade900.withOpacity(0.3),
                                  ],
                                ),
                                boxShadow: [
                                  BoxShadow(
                                    color: Colors.blue.withOpacity(0.2),
                                    blurRadius: 15,
                                    spreadRadius: 1,
                                  ),
                                ],
                                border: Border.all(
                                  color: Colors.blue.withOpacity(0.1),
                                  width: 1,
                                ),
                              ),
                              child: Column(
                                children: [
                                  // Animated Icons / Effects instead of Lottie
                                  Row(
                                    mainAxisAlignment: MainAxisAlignment.center,
                                    children: [
                                      for (int i = 0; i < 3; i++)
                                        TweenAnimationBuilder<double>(
                                          tween: Tween(begin: 0.8, end: 1.2),
                                          duration: Duration(
                                              milliseconds: 800 + (i * 100)),
                                          curve: Curves.easeInOut,
                                          builder: (context, value, child) {
                                            return Padding(
                                              padding:
                                                  const EdgeInsets.symmetric(
                                                      horizontal: 8),
                                              child: Transform.scale(
                                                scale: value,
                                                child: Container(
                                                  width: 40,
                                                  height: 40,
                                                  decoration: BoxDecoration(
                                                    color: [
                                                      Colors.green,
                                                      Colors.amber,
                                                      Colors.red
                                                    ][i]
                                                        .withOpacity(0.2),
                                                    shape: BoxShape.circle,
                                                    boxShadow: [
                                                      BoxShadow(
                                                        color: [
                                                          Colors.green,
                                                          Colors.amber,
                                                          Colors.red
                                                        ][i]
                                                            .withOpacity(0.3),
                                                        blurRadius: 10,
                                                        spreadRadius: 1,
                                                      ),
                                                    ],
                                                  ),
                                                  child: Icon(
                                                    [
                                                      Icons.person_outline,
                                                      Icons.trending_up,
                                                      Icons.star,
                                                    ][i],
                                                    color: [
                                                      Colors.green,
                                                      Colors.amber,
                                                      Colors.red,
                                                    ][i],
                                                  ),
                                                ),
                                              ),
                                            );
                                          },
                                        ),
                                    ],
                                  ),

                                  const Gap(20),

                                  // Glowing highlighted words in the text
                                  RichText(
                                    textAlign: TextAlign.center,
                                    text: TextSpan(
                                      style: const TextStyle(
                                        color: Colors.white,
                                        fontSize: 16,
                                        height: 1.5,
                                      ),
                                      children: [
                                        const TextSpan(
                                          text: "LevelUpToday is inspired by ",
                                        ),
                                        WidgetSpan(
                                          child: GlowText(
                                            "Solo Leveling",
                                            glowColor: Colors.purple,
                                            style: const TextStyle(
                                              color: Colors.white,
                                              fontWeight: FontWeight.bold,
                                              fontSize: 16,
                                            ),
                                          ),
                                        ),
                                        const TextSpan(
                                          text:
                                              ", transforming your personal goals into a ",
                                        ),
                                        WidgetSpan(
                                          child: GlowText(
                                            "gamified experience",
                                            glowColor: Colors.blue,
                                            style: const TextStyle(
                                              color: Colors.white,
                                              fontWeight: FontWeight.bold,
                                              fontSize: 16,
                                            ),
                                          ),
                                        ),
                                        const TextSpan(
                                          text:
                                              ". Complete daily tasks, gain experience, and ",
                                        ),
                                        WidgetSpan(
                                          child: GlowText(
                                            "level up",
                                            glowColor: Colors.green,
                                            style: const TextStyle(
                                              color: Colors.white,
                                              fontWeight: FontWeight.bold,
                                              fontSize: 16,
                                            ),
                                          ),
                                        ),
                                        const TextSpan(
                                          text: " your skills in real life.",
                                        ),
                                      ],
                                    ),
                                  ),
                                ],
                              ),
                            ),
                          );
                        },
                      ),

                      const Gap(40),

                      // Message with glowing words
                      TweenAnimationBuilder<double>(
                        tween: Tween(begin: 0.0, end: 1.0),
                        duration: const Duration(milliseconds: 1000),
                        curve: Curves.easeOutCubic,
                        builder: (context, value, child) {
                          return Opacity(
                            opacity: value,
                            child: Padding(
                              padding:
                                  const EdgeInsets.symmetric(horizontal: 16),
                              child: RichText(
                                textAlign: TextAlign.center,
                                text: TextSpan(
                                  style: const TextStyle(
                                    color: Colors.white,
                                    fontSize: 16,
                                    height: 1.5,
                                  ),
                                  children: [
                                    const TextSpan(
                                      text:
                                          "I created LevelUpToday to help people who lack ",
                                    ),
                                    WidgetSpan(
                                      child: GlowText(
                                        "discipline",
                                        glowColor: Colors.red,
                                        style: const TextStyle(
                                          color: Colors.white,
                                          fontWeight: FontWeight.bold,
                                          fontSize: 16,
                                        ),
                                      ),
                                    ),
                                    const TextSpan(
                                      text:
                                          " but want to improve themselves. Join me in the journey of ",
                                    ),
                                    WidgetSpan(
                                      child: GlowText(
                                        "leveling up",
                                        glowColor: Colors.blue,
                                        style: const TextStyle(
                                          color: Colors.white,
                                          fontWeight: FontWeight.bold,
                                          fontSize: 16,
                                        ),
                                      ),
                                    ),
                                    const TextSpan(
                                      text:
                                          " your skills and becoming a better version of yourself every day.",
                                    ),
                                  ],
                                ),
                              ),
                            ),
                          );
                        },
                      ),

                      const Gap(40),

                      // YouTube Button with pulse animation
                      TweenAnimationBuilder<double>(
                        tween: Tween(begin: 0.95, end: 1.05),
                        duration: const Duration(milliseconds: 1000),
                        curve: Curves.easeInOut,
                        builder: (context, value, child) {
                          return Transform.scale(
                            scale: value,
                            child: GestureDetector(
                              onTap: _launchYouTube,
                              child: Container(
                                padding: const EdgeInsets.symmetric(
                                    horizontal: 24, vertical: 16),
                                decoration: BoxDecoration(
                                  gradient: LinearGradient(
                                    colors: [
                                      Colors.red.shade600,
                                      Colors.red.shade800,
                                    ],
                                  ),
                                  borderRadius: BorderRadius.circular(30),
                                  boxShadow: [
                                    BoxShadow(
                                      color: Colors.red.withOpacity(0.5),
                                      blurRadius: 20,
                                      offset: const Offset(0, 5),
                                    ),
                                  ],
                                ),
                                child: Row(
                                  mainAxisSize: MainAxisSize.min,
                                  children: [
                                    const Icon(
                                      Icons.play_circle_fill,
                                      color: Colors.white,
                                      size: 28,
                                    ),
                                    const Gap(12),
                                    GlowText(
                                      "Visit My YouTube Channel",
                                      glowColor: Colors.white.withOpacity(0.5),
                                      style: const TextStyle(
                                        color: Colors.white,
                                        fontWeight: FontWeight.bold,
                                        fontSize: 16,
                                      ),
                                    ),
                                  ],
                                ),
                              ),
                            ),
                          );
                        },
                      ),

                      const Gap(40),

                      // Solo Leveling inspired section
                      TweenAnimationBuilder<double>(
                        tween: Tween(begin: 0.0, end: 1.0),
                        duration: const Duration(milliseconds: 1400),
                        curve: Curves.easeOutCubic,
                        builder: (context, value, child) {
                          return Opacity(
                            opacity: value,
                            child: Container(
                              padding: const EdgeInsets.symmetric(
                                  vertical: 20, horizontal: 24),
                              decoration: BoxDecoration(
                                gradient: LinearGradient(
                                  begin: Alignment.topLeft,
                                  end: Alignment.bottomRight,
                                  colors: [
                                    Colors.blue.withOpacity(0.2),
                                    Colors.purple.withOpacity(0.2),
                                  ],
                                ),
                                borderRadius: BorderRadius.circular(20),
                                border: Border.all(
                                  color: Colors.blue.withOpacity(0.3),
                                  width: 1,
                                ),
                              ),
                              child: Column(
                                children: [
                                  const Text(
                                    "Inspired by",
                                    style: TextStyle(
                                      color: Colors.white70,
                                      fontSize: 14,
                                    ),
                                  ),
                                  const Gap(8),
                                  GlowText(
                                    "SOLO LEVELING",
                                    glowColor: Colors.purple,
                                    style: const TextStyle(
                                      color: Colors.white,
                                      fontSize: 24,
                                      fontWeight: FontWeight.bold,
                                      letterSpacing: 3,
                                    ),
                                    blurRadius: 10,
                                  ),
                                ],
                              ),
                            ),
                          );
                        },
                      ),

                      const Gap(30),

                      // Copyright
                      Opacity(
                        opacity: _fadeInAnimation.value,
                        child: Text(
                          "© 2023 LevelUpToday. All rights reserved.",
                          style: TextStyle(
                            color: Colors.white.withOpacity(0.5),
                            fontSize: 12,
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}
