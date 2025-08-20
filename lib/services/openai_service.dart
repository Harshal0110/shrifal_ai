// services/openai_service.dart

import 'dart:convert';
import 'package:http/http.dart' as http;
import 'package:flutter_dotenv/flutter_dotenv.dart';

class OpenAIService {
  static Stream<String> streamGPTResponseWithHistory(
      List<Map<String, Object?>> messages) async* {
    final apiKey = dotenv.env['OPENAI_API_KEY'] ?? '';
    if (apiKey.isEmpty) {
      yield "❌ OpenAI API key not found. Please check your config.";
      return;
    }

    final url = Uri.parse('https://api.openai.com/v1/chat/completions');
    final headers = {
      'Content-Type': 'application/json',
      'Authorization': 'Bearer $apiKey',
    };

    final body = json.encode({
      'model': 'gpt-4o',
      'stream': true,
      'temperature': 0.7,
      'messages': messages,
    });

    try {
      final request = http.Request('POST', url)
        ..headers.addAll(headers)
        ..body = body;
      final response = await request.send();

      if (response.statusCode == 200) {
        // Use a LineSplitter to get full SSE lines
        final lines = response.stream
            .transform(utf8.decoder)
            .transform(const LineSplitter());
        await for (final line in lines) {
          if (!line.startsWith('data:')) continue;
          final data = line.substring(5).trim();
          if (data == '[DONE]') return;
          try {
            final jsonData = json.decode(data);
            final token = jsonData['choices'][0]['delta']?['content'];
            if (token != null) yield token;
          } catch (_) {
            // ignore parse errors
          }
        }
      } else {
        final errBody = await response.stream.bytesToString();
        yield "❌ OpenAI Error ${response.statusCode}: $errBody";
      }
    } catch (e) {
      yield "❌ Network error: $e";
    }
  }

  static Future<String> createChatCompletion(
      List<Map<String, Object?>> messages) async {
    final apiKey = dotenv.env['OPENAI_API_KEY'] ?? '';
    if (apiKey.isEmpty) return "❌ No API key";

    final url = Uri.parse('https://api.openai.com/v1/chat/completions');
    final response = await http.post(
      url,
      headers: {
        'Content-Type': 'application/json',
        'Authorization': 'Bearer $apiKey',
      },
      body: json.encode({
        'model': 'gpt-4o',
        'temperature': 0.3,
        'messages': messages,
      }),
    );

    if (response.statusCode == 200) {
      final data = json.decode(response.body);
      return data['choices'][0]['message']['content'] as String;
    } else {
      return "❌ Error ${response.statusCode}: ${response.body}";
    }
  }
}

