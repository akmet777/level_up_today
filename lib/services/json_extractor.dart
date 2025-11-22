import 'dart:convert';

class JsonExtractor {
  /// Extracts JSON objects from a text response
  static List<Map<String, dynamic>>? extractJson(String textResponse) {
    // Clean the text to remove markdown code block formatting
    String cleanedText = textResponse.trim();
    if (cleanedText.startsWith("```json")) {
      cleanedText = cleanedText.substring(7);
    } else if (cleanedText.startsWith("```")) {
      cleanedText = cleanedText.substring(3);
    }

    if (cleanedText.endsWith("```")) {
      cleanedText = cleanedText.substring(0, cleanedText.length - 3);
    }
    cleanedText = cleanedText.trim();

    // Try direct parsing first if it looks like a complete JSON
    if (cleanedText.startsWith('{') && cleanedText.endsWith('}')) {
      try {
        final jsonObj = json.decode(cleanedText);
        if (jsonObj is Map) {
          // Ensure proper type casting
          return [_convertToStringDynamicMap(jsonObj)];
        }
      } catch (e) {
        print("Direct JSON parsing failed: $e");
        // Continue with regex approach if direct parsing fails
      }
    }

    // Pattern matches string that starts with '{' and ends with '}'
    final RegExp pattern = RegExp(r'\{[^{}]*\}');
    final matches = pattern.allMatches(cleanedText);

    final List<Map<String, dynamic>> jsonObjects = [];

    for (final match in matches) {
      final jsonStr = match.group(0);
      if (jsonStr == null) continue;

      try {
        // Validate if the extracted string is valid JSON
        final jsonObj = json.decode(jsonStr);
        if (jsonObj is Map<String, dynamic>) {
          jsonObjects.add(jsonObj);
        }
      } catch (e) {
        // Extend the search for nested structures
        final extendedJsonStr =
            _extendSearch(cleanedText, match.start, match.end);
        try {
          final jsonObj = json.decode(extendedJsonStr);
          if (jsonObj is Map<String, dynamic>) {
            jsonObjects.add(jsonObj);
          }
        } catch (e) {
          // Handle cases where the extraction is not valid JSON
          continue;
        }
      }
    }

    return jsonObjects.isEmpty ? null : jsonObjects;
  }

  /// Converts Map<dynamic, dynamic> to Map<String, dynamic>
  static Map<String, dynamic> _convertToStringDynamicMap(Map map) {
    final result = <String, dynamic>{};

    map.forEach((key, value) {
      if (key is String) {
        if (value is Map) {
          // Recursively convert nested maps
          result[key] = _convertToStringDynamicMap(value);
        } else if (value is List) {
          // Convert list items if they are maps
          result[key] = _convertList(value);
        } else {
          result[key] = value;
        }
      }
    });

    return result;
  }

  /// Converts List with potentially nested maps
  static List<dynamic> _convertList(List list) {
    return list.map((item) {
      if (item is Map) {
        return _convertToStringDynamicMap(item);
      }
      return item;
    }).toList();
  }

  /// Extends the search to capture nested structures
  static String _extendSearch(String text, int start, int end) {
    int nestCount = 0;

    for (int i = start; i < text.length; i++) {
      if (text[i] == '{') {
        nestCount++;
      } else if (text[i] == '}') {
        nestCount--;
        if (nestCount == 0) {
          return text.substring(start, i + 1);
        }
      }
    }

    return text.substring(start, end);
  }
}
