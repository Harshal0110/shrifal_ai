import 'dart:convert';
import 'dart:io';

import 'package:flutter/material.dart';
import 'package:flutter_dotenv/flutter_dotenv.dart';
import 'package:http/http.dart' as http;
import 'package:path_provider/path_provider.dart';
import 'package:pdf/widgets.dart' as pw;
import 'package:share_plus/share_plus.dart';
import 'package:cross_file/cross_file.dart';
import '/services/gemini_service.dart';
import '/services/openai_service.dart';

import 'DraftsManagerScreen.dart';

class BlogWriterScreen extends StatefulWidget {
  const BlogWriterScreen({super.key});

  @override
  State<BlogWriterScreen> createState() => _BlogWriterScreenState();
}

class _BlogWriterScreenState extends State<BlogWriterScreen> {
  final TextEditingController _topicController = TextEditingController();
  bool _isLoading = false;
  String? _blogContent;
  String? _error;
  String? _savedDraftPath;

  @override
  void dispose() {
    _topicController.dispose();
    super.dispose();
  }

  Future<void> _generateBlog() async {
    final topic = _topicController.text.trim();
    if (topic.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Please enter a blog topic')),
      );
      return;
    }

    setState(() {
      _isLoading = true;
      _error = null;
      _blogContent = null;
    });

    try {
      final research = await fetchGeminiResearch(topic);
      final blog = await generateChatGPTBlog(topic, research);


      setState(() {
        _blogContent = blog;
      });
    } catch (e) {
      setState(() {
        _error = 'Error: $e';
      });
    } finally {
      setState(() {
        _isLoading = false;
      });
    }
  }

  Future<String> fetchGeminiResearch(String topic) async {
    final research = await GeminiService.fetchRealtimeAnswer(
        "Research summary for the following topic in Marathi:\n$topic"
    );

    if (research == null || research.isEmpty) {
      throw Exception("Failed to get research from Gemini");
    }

    return research;
  }


  Future<String> generateChatGPTBlog(String topic, String research) async {
    final prompt = """
Write a detailed, engaging blog post in Marathi based on the following topic and research material. Keep it easy to understand, culturally relevant, and informative.

Topic: $topic

Research:
$research

Blog:
""";

    final messages = [
      {'role': 'user', 'content': prompt}
    ];

    try {
      final result = await OpenAIService.createChatCompletion(messages);
      if (result.startsWith("❌")) {
        // Handle error message
        throw Exception(result);
      }
      return result;
    } catch (e) {
      throw Exception('ChatGPT blog generation failed: $e');
    }
  }

  Future<void> _saveDraft() async {
    if (_blogContent == null) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('No blog content to save')),
      );
      return;
    }

    try {
      final dir = await getApplicationDocumentsDirectory();
      final file = File('${dir.path}/blog_draft_${DateTime.now().millisecondsSinceEpoch}.txt');
      await file.writeAsString(_blogContent!);

      setState(() {
        _savedDraftPath = file.path;
      });

      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Draft saved at ${file.path}')),
      );
    } catch (e) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Failed to save draft: $e')),
      );
    }
  }

  Future<void> _shareText() async {
    if (_blogContent == null) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('No blog content to share')),
      );
      return;
    }

    await SharePlus.instance.share(
      ShareParams(
        text: _blogContent!,
        subject: 'My Shrifal Blog',
      ),
    );

  }

  Future<void> _sharePdf() async {
    if (_blogContent == null) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('No blog content to share')),
      );
      return;
    }

    final pdf = pw.Document();
    pdf.addPage(
      pw.Page(
        build: (context) => pw.Padding(
          padding: const pw.EdgeInsets.all(16),
          child: pw.Text(_blogContent!),
        ),
      ),
    );

    final bytes = await pdf.save();
    final dir = await getTemporaryDirectory();
    final file = File('${dir.path}/shrifal_blog_${DateTime.now().millisecondsSinceEpoch}.pdf');
    await file.writeAsBytes(bytes);

    final xfile = XFile(file.path);

    await SharePlus.instance.share(
      ShareParams(
        text: 'My Shrifal Blog PDF',
        files: [xfile],
      ),
    );

  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Blog Writer'),
        actions: [
          IconButton(
            icon: const Icon(Icons.drafts),
            tooltip: 'Manage Drafts',
            onPressed: () {
              Navigator.push(
                context,
                MaterialPageRoute(builder: (_) => const DraftsManagerScreen()),
              );
            },
          ),
        ],
      ),
      body: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          children: [
            TextField(
              controller: _topicController,
              decoration: const InputDecoration(
                labelText: 'Enter blog topic',
                border: OutlineInputBorder(),
                hintText: 'उदाहरणार्थ: महाराष्ट्रातील शेतकऱ्यांसाठी नवीन योजना',
              ),
              minLines: 1,
              maxLines: 2,
            ),
            const SizedBox(height: 16),
            ElevatedButton.icon(
              icon: _isLoading
                  ? const SizedBox(
                width: 18,
                height: 18,
                child: CircularProgressIndicator(color: Colors.white, strokeWidth: 2),
              )
                  : const Icon(Icons.article),
              label: Text(_isLoading ? 'Generating...' : 'Generate Blog'),
              onPressed: _isLoading ? null : _generateBlog,
            ),
            const SizedBox(height: 20),
            Expanded(
              child: _error != null
                  ? Text(_error!, style: const TextStyle(color: Colors.red))
                  : _blogContent != null
                  ? SingleChildScrollView(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    SelectableText(_blogContent!),
                    const SizedBox(height: 20),
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                      children: [
                        ElevatedButton.icon(
                          onPressed: _saveDraft,
                          icon: const Icon(Icons.save),
                          label: const Text('Save Draft'),
                        ),
                        ElevatedButton.icon(
                          onPressed: _shareText,
                          icon: const Icon(Icons.share),
                          label: const Text('Share Text'),
                        ),
                        ElevatedButton.icon(
                          onPressed: _sharePdf,
                          icon: const Icon(Icons.picture_as_pdf),
                          label: const Text('Share PDF'),
                        ),
                      ],
                    ),
                  ],
                ),
              )
                  : const Center(child: Text('Enter a topic and generate your blog')),
            ),
          ],
        ),
      ),
    );
  }
}
