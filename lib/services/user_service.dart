import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';

class UserService {
  static final FirebaseFirestore _firestore = FirebaseFirestore.instance;
  static final FirebaseAuth _auth = FirebaseAuth.instance;

  static Stream<DocumentSnapshot> getUserStream() {
    final userId = _auth.currentUser?.uid;
    if (userId == null) throw Exception('User not authenticated');

    return _firestore.collection('users').doc(userId).snapshots();
  }

  static Future<void> updateUserData(Map<String, dynamic> data) async {
    final userId = _auth.currentUser?.uid;
    if (userId == null) throw Exception('User not authenticated');

    await _firestore.collection('users').doc(userId).update(data);
  }

  static Future<void> updateStreak() async {
    final userId = _auth.currentUser?.uid;
    if (userId == null) return;

    try {
      final userRef = _firestore.collection('users').doc(userId);
      final userDoc = await userRef.get();

      if (!userDoc.exists) return;

      final userData = userDoc.data()!;
      final lastActivityDate = userData['lastActivityDate'] != null
          ? (userData['lastActivityDate'] as Timestamp).toDate()
          : null;
      final streak = userData['streak'] ?? 0;

      final now = DateTime.now();
      final today = DateTime(now.year, now.month, now.day);

      if (lastActivityDate == null) {
        await userRef.update({
          'streak': 1,
          'lastActivityDate': Timestamp.fromDate(today),
        });
      } else {
        final lastDate = DateTime(
          lastActivityDate.year,
          lastActivityDate.month,
          lastActivityDate.day,
        );

        final difference = today.difference(lastDate).inDays;

        if (difference == 0) return;
        if (difference == 1) {
          await userRef.update({
            'streak': streak + 1,
            'lastActivityDate': Timestamp.fromDate(today),
          });
        } else {
          await userRef.update({
            'streak': 1,
            'lastActivityDate': Timestamp.fromDate(today),
          });
        }
      }
    } catch (e) {
      print('Error updating streak: $e');
    }
  }
}
