import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:http/http.dart' as http;
import 'package:flutter_dotenv/flutter_dotenv.dart';

class TextToImageScreen extends StatefulWidget {
  const TextToImageScreen({super.key});

  @override
  State<TextToImageScreen> createState() => _TextToImageScreenState();
}

class _TextToImageScreenState extends State<TextToImageScreen> {
  final TextEditingController _promptController = TextEditingController();
  bool _isLoading = false;
  String? _imageUrl;
  String? _error;

  // Load the API key from .env
  late final String apiKey = dotenv.env['GEMINI_API_KEY'] ?? "";
  static const String apiUrl = "https://gemini.googleapis.com/v1/images:generate";

  Future<void> generateImage(String prompt) async {
    setState(() {
      _isLoading = true;
      _error = null;
      _imageUrl = null;
    });

    try {
      final response = await http.post(
        Uri.parse(apiUrl),
        headers: {
          "Content-Type": "application/json",
          "Authorization": "Bearer $apiKey",
        },
        body: jsonEncode({
          "prompt": prompt,
          "imageConfig": {
            "height": 512,
            "width": 512,
            "format": "PNG",
          },
          "samples": 1,
        }),
      );

      if (response.statusCode == 200) {
        final data = jsonDecode(response.body);
        final images = data['images'] as List<dynamic>?;
        if (images != null && images.isNotEmpty) {
          setState(() {
            _imageUrl = images[0]['uri'] as String;
          });
        } else {
          setState(() {
            _error = "No images found in response.";
          });
        }
      } else {
        setState(() {
          _error = "Failed to generate image: ${response.statusCode}";
        });
      }
    } catch (e) {
      setState(() {
        _error = "Error: $e";
      });
    } finally {
      setState(() {
        _isLoading = false;
      });
    }
  }

  Widget _buildImage() {
    if (_imageUrl == null) return Container();

    return Padding(
      padding: const EdgeInsets.only(top: 24),
      child: Image.network(
        _imageUrl!,
        fit: BoxFit.contain,
      ),
    );
  }

  @override
  void dispose() {
    _promptController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text("Gemini Text to Image")),
      body: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          children: [
            TextField(
              controller: _promptController,
              decoration: InputDecoration(
                labelText: "Enter your image prompt",
                border: const OutlineInputBorder(),
                hintText: "उदाहरणार्थ: शेतकरी हातात नांगर घेऊन, माळरानावर",
              ),
              minLines: 2,
              maxLines: 4,
            ),
            const SizedBox(height: 16),
            ElevatedButton.icon(
              icon: _isLoading
                  ? SizedBox(
                height: 16,
                width: 16,
                child: CircularProgressIndicator(
                  strokeWidth: 2,
                  color: Colors.white,
                ),
              )
                  : const Icon(Icons.image),
              label: Text(_isLoading ? "Generating..." : "Generate Image"),
              onPressed: _isLoading
                  ? null
                  : () {
                final prompt = _promptController.text.trim();
                if (prompt.isEmpty) {
                  ScaffoldMessenger.of(context).showSnackBar(
                    const SnackBar(content: Text('Please enter a prompt')),
                  );
                  return;
                }
                generateImage(prompt);
              },
            ),
            if (_error != null) ...[
              const SizedBox(height: 16),
              Text(_error!, style: const TextStyle(color: Colors.red)),
            ],
            Expanded(child: SingleChildScrollView(child: _buildImage())),
          ],
        ),
      ),
    );
  }
}
