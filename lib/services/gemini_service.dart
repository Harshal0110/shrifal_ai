// lib/services/gemini_service.dart
import 'dart:convert';
import 'package:http/http.dart' as http;
import 'package:flutter_dotenv/flutter_dotenv.dart';

class GeminiService {
  static Future<String?> fetchRealtimeAnswer(String query) async {
    final apiKey = dotenv.env['GEMINI_API_KEY'];
    if (apiKey == null || apiKey.isEmpty) {
      print("❌ Gemini API key missing");
      return null;
    }

    final url = Uri.parse(
      'https://generativelanguage.googleapis.com/v1beta/models/gemini-2.5-pro:generateContent?key=$apiKey',
    );

    final headers = {'Content-Type': 'application/json'};

    // Modify the body to include the 'tools' parameter for Google Search
    final body = json.encode({
      "contents": [
        {
          "parts": [
            {
              // You can keep the prompt explicitly asking for up-to-date info,
              // but the 'tools' parameter is what truly enables the search.
              "text": "Using the latest information available, answer this:\n$query"
            }
          ]
        }
      ],
      "tools": [ // <--- ADD THIS SECTION
        {
          "googleSearch": {} // This tells Gemini to use the Google Search tool
        }
      ],
      // Optional: You can also add generation config or safety settings here if needed
      // "generationConfig": {
      //   "temperature": 0.9,
      //   "topK": 1,
      //   "topP": 1,
      //   "maxOutputTokens": 2048,
      //   "stopSequences": [],
      // },
      // "safetySettings": [
      //   {"category": "HARM_CATEGORY_HARASSMENT", "threshold": "BLOCK_NONE"},
      //   {"category": "HARM_CATEGORY_HATE_SPEECH", "threshold": "BLOCK_NONE"},
      //   {"category": "HARM_CATEGORY_SEXUALLY_EXPLICIT", "threshold": "BLOCK_NONE"},
      //   {"category": "HARM_CATEGORY_DANGEROUS_CONTENT", "threshold": "BLOCK_NONE"}
      // ]
    });

    try {
      final response = await http.post(url, headers: headers, body: body);

      if (response.statusCode == 200) {
        final data = json.decode(response.body);
        final candidates = data['candidates'];

        if (candidates != null && candidates.isNotEmpty) {
          final content = candidates[0]['content'];
          final parts = content['parts'];

          if (parts != null && parts.isNotEmpty && parts[0]['text'] != null) {
            // Optionally, you can also extract and display groundingMetadata (citations)
            final groundingMetadata = data['promptFeedback']?['groundingMetadata'];
            if (groundingMetadata != null && groundingMetadata['webSearchQueries'] != null) {
              print("\n--- Search Queries Used ---");
              for (var query in groundingMetadata['webSearchQueries']) {
                print("Query: $query");
              }
            }
            if (groundingMetadata != null && groundingMetadata['groundingChunks'] != null) {
              print("\n--- Sources ---");
              for (var chunk in groundingMetadata['groundingChunks']) {
                print("Title: ${chunk['title']}, URI: ${chunk['uri']}");
              }
            }

            return parts[0]['text'].toString().trim();
          }
        }
        print("❌ Gemini responded but no valid content found.");
        return null;
      } else {
        print("❌ Gemini API Error ${response.statusCode}: ${response.body}");
        // You might want to print the full error body for debugging
        print("Error Body: ${response.body}");
        return null;
      }
    } catch (e) {
      print("❌ Gemini API Exception: $e");
      return null;
    }
  }

}