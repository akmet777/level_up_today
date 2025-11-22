import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';

class UserStateService {
  static Future<Map<String, bool>> checkUserState() async {
    final uid = FirebaseAuth.instance.currentUser?.uid;
    if (uid == null) {
      return {'hasGoal': false, 'hasTodaysTasks': false};
    }

    try {
      final userDoc =
          await FirebaseFirestore.instance.collection('users').doc(uid).get();

      final hasGoal = userDoc.exists && userDoc.data()?['goal'] != null;

      if (hasGoal) {
        final today = DateTime.now();
        final startOfDay = DateTime(today.year, today.month, today.day);

        final tasksQuery = await FirebaseFirestore.instance
            .collection('tasks')
            .where('userId', isEqualTo: uid)
            .where('createdAt', isGreaterThanOrEqualTo: startOfDay)
            .get();

        return {'hasGoal': true, 'hasTodaysTasks': tasksQuery.docs.length >= 3};
      }

      return {'hasGoal': false, 'hasTodaysTasks': false};
    } catch (e) {
      print('Error checking user state: $e');
      return {'hasGoal': false, 'hasTodaysTasks': false};
    }
  }

  static Future<void> checkStreak() async {
    final user = FirebaseAuth.instance.currentUser;
    if (user == null) return;

    try {
      final userRef =
          FirebaseFirestore.instance.collection('users').doc(user.uid);
      final userDoc = await userRef.get();

      if (!userDoc.exists) return;

      final userData = userDoc.data()!;
      final lastActivityDate = userData['lastActivityDate'] != null
          ? (userData['lastActivityDate'] as Timestamp).toDate()
          : null;

      if (lastActivityDate == null) return;

      final now = DateTime.now();
      final today = DateTime(now.year, now.month, now.day);
      final lastDate = DateTime(
        lastActivityDate.year,
        lastActivityDate.month,
        lastActivityDate.day,
      );

      if (today.difference(lastDate).inDays > 1) {
        await userRef.update({'streak': 0});
      }
    } catch (e) {
      print('Error checking streak: $e');
    }
  }
}
