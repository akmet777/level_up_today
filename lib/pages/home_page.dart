import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter_glow/flutter_glow.dart';
import 'package:gap/gap.dart';
import '../components/task_card.dart';
import '../pages/auth_page.dart';
import '../pages/settings_page.dart';
import '../services/task_generator.dart';
import '../services/user_service.dart';
import '../services/task_service.dart';
import '../components/home/level_header.dart';
import '../components/home/exp_progress.dart';
import '../components/home/streak_display.dart';

class HomePage extends StatefulWidget {
  const HomePage({super.key});

  @override
  State<HomePage> createState() => _HomePageState();
}

class _HomePageState extends State<HomePage>
    with SingleTickerProviderStateMixin {
  final User? user = FirebaseAuth.instance.currentUser;
  late AnimationController _expController;
  late Animation<double> _expAnimation;
  final Set<String> _pendingTaskCompletions = {};

  @override
  void initState() {
    super.initState();
    _expController = AnimationController(
      duration: const Duration(milliseconds: 1500),
      vsync: this,
    );
  }

  @override
  void dispose() {
    _expController.dispose();
    super.dispose();
  }

  Future<void> _animateExpGain(double startValue, double endValue) async {
    _expAnimation = Tween<double>(
      begin: startValue,
      end: endValue,
    ).animate(CurvedAnimation(
      parent: _expController,
      curve: Curves.easeOutCubic,
    ));

    _expController.forward(from: 0);
  }

  Future<void> _completeTask(String taskId, int expReward) async {
    if (_pendingTaskCompletions.contains(taskId)) return;

    setState(() => _pendingTaskCompletions.add(taskId));

    try {
      await TaskService.completeTask(taskId, expReward);
      await UserService.updateStreak();
    } catch (e) {
      print('Error completing task: $e');
    } finally {
      if (mounted) {
        setState(() => _pendingTaskCompletions.remove(taskId));
      }
    }
  }

  void _showLevelUpMessage(int newLevel) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Row(
          children: [
            const Icon(Icons.emoji_events, color: Colors.amber),
            const SizedBox(width: 10),
            Text('Level Up! You are now level $newLevel!'),
          ],
        ),
        behavior: SnackBarBehavior.floating,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
        backgroundColor: Colors.blue.shade700,
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color.fromARGB(255, 5, 13, 59),
      body: SafeArea(
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 20),
          child: StreamBuilder(
            stream: UserService.getUserStream(),
            builder: (context, userSnapshot) {
              if (!userSnapshot.hasData) {
                return const Center(
                    child: CircularProgressIndicator(color: Colors.blue));
              }

              final userData =
                  userSnapshot.data!.data() as Map<String, dynamic>;
              final level = userData['level'] ?? 1;
              final currentExp = userData['currentExp'] ?? 0;
              final requiredExp = userData['requiredExp'] ?? 100;
              final streak = userData['streak'] ?? 0;
              final goal = userData['goal'] ?? 'No goal set';

              return Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Gap(20),
                  LevelHeader(
                    level: level,
                    goal: goal,
                    onSettingsTap: () => Navigator.push(
                      context,
                      MaterialPageRoute(
                          builder: (context) => const SettingsPage()),
                    ),
                  ),
                  const Gap(20),
                  ExpProgress(
                    currentExp: currentExp,
                    requiredExp: requiredExp,
                    progress: currentExp / requiredExp,
                  ),
                  const Gap(20),
                  StreakDisplay(streak: streak),
                  const Gap(20),
                  const Text(
                    'TODAY\'S QUESTS',
                    style: TextStyle(
                      color: Colors.white,
                      fontSize: 16,
                      fontWeight: FontWeight.bold,
                      letterSpacing: 1.2,
                    ),
                  ),
                  const Gap(16),
                  Expanded(
                    child: _buildTasksList(),
                  ),
                ],
              );
            },
          ),
        ),
      ),
    );
  }

  Widget _buildTasksList() {
    return StreamBuilder(
      stream: TaskService.getTasksStream(),
      builder: (context, taskSnapshot) {
        if (!taskSnapshot.hasData) {
          return const Center(
              child: CircularProgressIndicator(color: Colors.blue));
        }

        final tasks = taskSnapshot.data!.docs;

        if (tasks.isEmpty) {
          return _buildEmptyTasksView();
        }

        return ListView.builder(
          padding: EdgeInsets.zero,
          physics: const BouncingScrollPhysics(),
          itemCount: tasks.length,
          itemBuilder: (context, index) {
            final task = tasks[index].data() as Map<String, dynamic>;
            final taskId = task['id'] as String;
            final isCompleted = task['isCompleted'] ?? false;
            final isPending = _pendingTaskCompletions.contains(taskId);

            return TaskCard(
              id: taskId,
              title: task['title'] ?? '',
              description: task['description'] ?? '',
              expReward: task['expReward'] ?? 0,
              difficulty: task['difficulty'] ?? 'medium',
              isCompleted: isPending || isCompleted,
              onComplete: (_) {
                if (!isPending && !isCompleted) {
                  _completeTask(taskId, task['expReward'] ?? 0);
                }
              },
            );
          },
        );
      },
    );
  }

  Widget _buildEmptyTasksView() {
    return Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Icon(Icons.task_alt, color: Colors.blue.shade300, size: 60),
          const Gap(20),
          const Text(
            'No tasks for today',
            style: TextStyle(color: Colors.white, fontSize: 18),
          ),
          const Gap(20),
          ElevatedButton.icon(
            icon: const Icon(Icons.add),
            label: const Text('Generate Tasks'),
            style: ElevatedButton.styleFrom(
              backgroundColor: Colors.blue.shade700,
              foregroundColor: Colors.white,
              padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 12),
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(10),
              ),
            ),
            onPressed: () => _generateTasks(),
          ),
        ],
      ),
    );
  }

  Future<void> _generateTasks() async {
    showDialog(
      context: context,
      barrierDismissible: false,
      builder: (context) => const Center(
        child: Column(
          children: [
            CircularProgressIndicator(color: Colors.blue),
            Text(
              "Generating Today's Tasks",
              style: TextStyle(
                color: Colors.blue,
                fontWeight: FontWeight.bold,
                fontSize: 16,
              ),
            )
          ],
        ),
      ),
    );

    try {
      final userDoc = await FirebaseFirestore.instance
          .collection('users')
          .doc(FirebaseAuth.instance.currentUser!.uid)
          .get();
      final userData = userDoc.data();

      await TaskGenerator.generateDailyTasks(
        userId: FirebaseAuth.instance.currentUser!.uid,
        goal: userData?['goal'] ?? '',
        userLevel: userData?['level'] ?? 1,
      );

      if (mounted) {
        Navigator.pop(context);
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text('New tasks generated!'),
            backgroundColor: Colors.green,
            behavior: SnackBarBehavior.floating,
          ),
        );
      }
    } catch (e) {
      if (mounted) {
        Navigator.pop(context);
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('Error generating tasks: $e'),
            backgroundColor: Colors.red,
            behavior: SnackBarBehavior.floating,
          ),
        );
      }
    }
  }
}
