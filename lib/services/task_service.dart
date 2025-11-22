import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';

class TaskService {
  static final FirebaseFirestore _firestore = FirebaseFirestore.instance;
  static final FirebaseAuth _auth = FirebaseAuth.instance;

  static Stream<QuerySnapshot> getTasksStream() {
    final userId = _auth.currentUser?.uid;
    if (userId == null) throw Exception('User not authenticated');

    return _firestore
        .collection('users')
        .doc(userId)
        .collection('tasks')
        .where('createdAt',
            isGreaterThanOrEqualTo:
                DateTime.now().subtract(const Duration(days: 1)))
        .snapshots();
  }

  static Future<void> completeTask(String taskId, int expReward) async {
    final userId = _auth.currentUser?.uid;
    if (userId == null) throw Exception('User not authenticated');

    final userRef = _firestore.collection('users').doc(userId);
    final taskRef = _firestore
        .collection('users')
        .doc(userId)
        .collection('tasks')
        .doc(taskId);

    await _firestore.runTransaction((transaction) async {
      final userDoc = await transaction.get(userRef);
      final currentExp = userDoc.data()?['currentExp'] ?? 0;
      final requiredExp = userDoc.data()?['requiredExp'] ?? 100;
      final level = userDoc.data()?['level'] ?? 1;

      int newExp = currentExp + expReward;
      int newLevel = level;
      int newRequiredExp = requiredExp;

      while (newExp >= newRequiredExp) {
        newExp -= newRequiredExp;
        newLevel++;
        newRequiredExp = newLevel * 100;
      }

      transaction.update(taskRef, {'isCompleted': true});
      transaction.update(userRef, {
        'currentExp': newExp,
        'level': newLevel,
        'requiredExp': newRequiredExp,
      });

      return {
        'newExp': newExp,
        'newLevel': newLevel,
        'newRequiredExp': newRequiredExp,
        'leveledUp': newLevel > level,
      };
    });
  }
}
