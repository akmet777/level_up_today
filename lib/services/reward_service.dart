import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';

class RewardService {
  static final FirebaseFirestore _firestore = FirebaseFirestore.instance;
  static final FirebaseAuth _auth = FirebaseAuth.instance;

  // Reward types
  static const String BADGE = 'badge';
  static const String THEME = 'theme';
  static const String FEATURE = 'feature';
  static const String STREAK_MULTIPLIER = 'streak_multiplier';

  // Define level milestones and rewards
  static final Map<int, Map<String, dynamic>> levelRewards = {
    5: {
      'type': BADGE,
      'name': 'Apprentice',
      'description': 'You\'ve taken your first steps to greatness',
      'icon': 'assets/badges/apprentice.png',
    },
    10: {
      'type': THEME,
      'name': 'Shadow Theme',
      'description': 'Unlock the shadow theme for your app',
      'preview': 'assets/themes/shadow_preview.png',
    },
    15: {
      'type': STREAK_MULTIPLIER,
      'name': 'Double XP',
      'description': 'Earn double XP for completed tasks for 3 days',
      'multiplier': 2.0,
      'duration': 3, // days
    },
    25: {
      'type': FEATURE,
      'name': 'Task Customization',
      'description': 'You can now customize your daily tasks',
      'featureKey': 'can_customize_tasks',
    },
    50: {
      'type': BADGE,
      'name': 'Hunter',
      'description': 'You\'ve demonstrated impressive persistence',
      'icon': 'assets/badges/hunter.png',
    },
    // Add more rewards...
  };

  // Check if user leveled up and award any rewards
  static Future<Map<String, dynamic>?> checkLevelUp(
      int previousLevel, int newLevel) async {
    final user = _auth.currentUser;
    if (user == null) return null;

    Map<String, dynamic>? earnedReward;

    // Check all levels between previous and new to see if any reward should be given
    for (int level = previousLevel + 1; level <= newLevel; level++) {
      if (levelRewards.containsKey(level)) {
        // User reached a reward milestone
        final reward = levelRewards[level]!;

        // Record that this reward was given
        await _firestore
            .collection('users')
            .doc(user.uid)
            .collection('rewards')
            .add({
          'type': reward['type'],
          'name': reward['name'],
          'receivedAt': FieldValue.serverTimestamp(),
          'level': level,
          'claimed': false,
          ...reward,
        });

        // Return the most recent reward (if multiple levels were gained)
        earnedReward = {
          ...reward,
          'level': level,
        };
      }
    }

    return earnedReward;
  }

  // Get all rewards for current user
  static Future<List<Map<String, dynamic>>> getUserRewards() async {
    final user = _auth.currentUser;
    if (user == null) return [];

    final rewardsSnapshot = await _firestore
        .collection('users')
        .doc(user.uid)
        .collection('rewards')
        .get();

    return rewardsSnapshot.docs
        .map((doc) => {...doc.data(), 'id': doc.id})
        .toList();
  }

  // Mark a reward as claimed
  static Future<void> claimReward(String rewardId) async {
    final user = _auth.currentUser;
    if (user == null) return;

    await _firestore
        .collection('users')
        .doc(user.uid)
        .collection('rewards')
        .doc(rewardId)
        .update({'claimed': true});
  }

  // Apply a reward's effect (e.g., activate a theme)
  static Future<void> applyReward(Map<String, dynamic> reward) async {
    final user = _auth.currentUser;
    if (user == null) return;

    switch (reward['type']) {
      case THEME:
        // Apply the theme
        await _firestore.collection('users').doc(user.uid).update({
          'activeTheme': reward['name'],
        });
        break;

      case STREAK_MULTIPLIER:
        // Calculate expiry date
        final now = DateTime.now();
        final expiryDate = now.add(Duration(days: reward['duration']));

        await _firestore.collection('users').doc(user.uid).update({
          'activeMultiplier': reward['multiplier'],
          'multiplierExpiry': Timestamp.fromDate(expiryDate),
        });
        break;

      case FEATURE:
        // Unlock the feature
        await _firestore.collection('users').doc(user.uid).update({
          'features.${reward['featureKey']}': true,
        });
        break;
    }
  }
}
