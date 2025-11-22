import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:google_generative_ai/google_generative_ai.dart';

import 'package:the_system_app/services/json_extractor.dart';

class TaskGenerator {
  static const apiKey = 'AIzaSyBsIuHvMfQ0JRPUSvAvLOFW_d6lsKvaz6M';

  static Future<void> generateDailyTasks({
    required String userId,
    required String goal,
    required int userLevel,
  }) async {
    try {
      final model = GenerativeModel(
        model: 'gemini-2.0-flash',
        apiKey: apiKey,
      );

      // Prompt for JSON response
      final prompt = '''
      Generate 3 daily tasks for someone pursuing this goal: "$goal" at level $userLevel.
      think the max level is 100
      Return the response ONLY in this JSON format, with no additional text:
      {
        "tasks": [
          {
            "title": "Task name",
            "description": "Detailed explanation",
            "expReward": number between 20-50,
            "difficulty": "easy/medium/hard"
          }
        ]
      }

      Make tasks progressively challenging. Do not include any text outside the JSON structure.
      ''';

      final content = [Content.text(prompt)];
      final response = await model.generateContent(content);

      if (response.text == null) throw Exception('No response from AI');

      print("Raw response: ${response.text}");

      // Extract JSON from the response using JsonExtractor
      final jsonObjects = JsonExtractor.extractJson(response.text!);
      if (jsonObjects == null || jsonObjects.isEmpty) {
        throw Exception('No valid JSON found in response');
      }

      print("Extracted JSON: $jsonObjects");

      // Check if 'tasks' key exists and is a list
      if (!jsonObjects[0].containsKey("tasks")) {
        throw Exception('Response JSON does not contain tasks key');
      }

      final tasks = jsonObjects[0]["tasks"];
      if (tasks == null) {
        throw Exception('Tasks field is null');
      }

      if (tasks is! List) {
        throw Exception('Tasks field is not a list: ${tasks.runtimeType}');
      }

      final timestamp = DateTime.now();

      // Save tasks with timestamp
      await _saveTasks(userId, tasks, timestamp);

      // Update user document with generation timestamp
      await FirebaseFirestore.instance.collection('users').doc(userId).update({
        'lastTaskGeneration': timestamp,
      });
    } catch (e) {
      print('Error generating tasks: $e');
      throw Exception('Failed to generate tasks: $e');
    }
  }

  static Future<void> _saveTasks(
      String userId, List<dynamic> tasks, DateTime generationTime) async {
    final batch = FirebaseFirestore.instance.batch();
    final userTasksRef = FirebaseFirestore.instance
        .collection('users')
        .doc(userId)
        .collection('tasks');

    for (var task in tasks) {
      if (task is Map<String, dynamic>) {
        final taskDoc = userTasksRef.doc();
        batch.set(taskDoc, {
          'id': taskDoc.id,
          'title': task['title'],
          'description': task['description'],
          'expReward': task['expReward'],
          'difficulty': task['difficulty'],
          'createdAt': generationTime,
          'isCompleted': false,
          'generationDate': generationTime
              .toIso8601String()
              .split('T')[0], // YYYY-MM-DD format
        });
      }
    }

    await batch.commit();
  }
}
