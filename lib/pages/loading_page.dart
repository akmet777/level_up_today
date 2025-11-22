import 'package:flutter/material.dart';
import 'package:gap/gap.dart';
import 'package:the_system_app/components/loading/loading_indicator.dart';
import 'package:the_system_app/components/loading/quote_card.dart';
import 'package:the_system_app/pages/goal_setting_page.dart';
import 'package:the_system_app/pages/home_page.dart';
import 'package:the_system_app/services/quote_service.dart';
import 'package:the_system_app/services/user_state_service.dart';

class LoadingPage extends StatefulWidget {
  const LoadingPage({super.key});

  @override
  State<LoadingPage> createState() => _LoadingPageState();
}

class _LoadingPageState extends State<LoadingPage> {
  bool _isReadyToNavigate = false;
  late Future<Map<String, bool>> _userStateFuture;
  late Map<String, String> _currentQuote;

  @override
  void initState() {
    super.initState();
    // Initialize _userStateFuture immediately
    _userStateFuture = UserStateService.checkUserState();
    _currentQuote = QuoteService.getRandomQuote();
    _initialize();
  }

  Future<void> _initialize() async {
    await UserStateService.checkStreak();

    // Add a 3-second delay before allowing navigation
    await Future.delayed(const Duration(seconds: 3));
    if (mounted) {
      setState(() => _isReadyToNavigate = true);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color.fromARGB(255, 5, 13, 59),
      body: Center(
        child: FutureBuilder<Map<String, bool>>(
          future: _userStateFuture,
          builder: (context, snapshot) {
            if (snapshot.connectionState == ConnectionState.done &&
                !snapshot.hasError &&
                _isReadyToNavigate) {
              WidgetsBinding.instance.addPostFrameCallback((_) {
                final userState = snapshot.data!;
                Navigator.of(context).pushReplacement(
                  MaterialPageRoute(
                    builder: (context) =>
                        userState['hasGoal']! ? HomePage() : GoalSettingPage(),
                  ),
                );
              });
            }

            return Padding(
              padding: const EdgeInsets.all(30.0),
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  // App Logo
                  Container(
                    width: 80,
                    height: 80,
                    decoration: BoxDecoration(
                      color: Colors.blue.withOpacity(0.2),
                      shape: BoxShape.circle,
                    ),
                    child: Padding(
                      padding: const EdgeInsets.all(15.0),
                      child: Image.asset(
                        "assets/pictures/login.png",
                        fit: BoxFit.contain,
                      ),
                    ),
                  ),
                  const Gap(30),
                  QuoteCard(quote: _currentQuote),
                  const Gap(40),
                  const LoadingIndicator(),
                ],
              ),
            );
          },
        ),
      ),
    );
  }
}
