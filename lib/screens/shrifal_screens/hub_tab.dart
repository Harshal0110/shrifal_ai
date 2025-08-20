// screens/shrifal_screens/hub_tab.dart

import 'package:flutter/material.dart';

// Import your feature screens (create these separately)
import 'text_to_image_screen.dart';
import 'resume_form_screen.dart';
import 'blog_writer_screen.dart';

class HubScreen extends StatelessWidget {
  const HubScreen({super.key});

  final List<Map<String, String>> plugins = const [
    {
      'title': 'Text to Image',
      'desc': 'Generate beautiful images from your imagination using Stability AI.',
      'icon': '🖼️',
      'status': 'active',
    },
    {
      'title': 'Image to Video',
      'desc': 'Create cinematic videos from images.',
      'icon': '🎥',
      'status': 'coming_soon',
    },
    {
      'title': 'Resume Writer',
      'desc': 'Build professional resumes in seconds with 10 elegant templates.',
      'icon': '📄',
      'status': 'active',
    },
    {
      'title': 'Blog Writer',
      'desc': 'Generate researched blogs using Gemini + ChatGPT.',
      'icon': '✍️',
      'status': 'active',
    },
    {
      'title': 'Song Generator',
      'desc': 'Turn feelings into lyrics and melodies.',
      'icon': '🎶',
      'status': 'coming_soon',
    },
  ];

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Scaffold(
      appBar: AppBar(
        title: const Text('Shrifal Hub'),
        centerTitle: true,
        backgroundColor: theme.scaffoldBackgroundColor,
        elevation: 0,
      ),
      body: ListView.builder(
        padding: const EdgeInsets.all(16),
        itemCount: plugins.length,
        itemBuilder: (context, index) {
          final plugin = plugins[index];
          final isActive = plugin['status'] == 'active';

          return Card(
            margin: const EdgeInsets.only(bottom: 16),
            shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
            elevation: 2,
            child: Padding(
              padding: const EdgeInsets.all(16),
              child: Row(
                children: [
                  Text(plugin['icon'] ?? '', style: const TextStyle(fontSize: 32)),
                  const SizedBox(width: 16),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          plugin['title'] ?? '',
                          style: theme.textTheme.titleMedium?.copyWith(fontWeight: FontWeight.bold),
                        ),
                        const SizedBox(height: 4),
                        Text(
                          plugin['desc'] ?? '',
                          style: theme.textTheme.bodySmall?.copyWith(color: theme.hintColor),
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(width: 12),
                  ElevatedButton(
                    onPressed: isActive
                        ? () {
                      _navigateToFeature(context, plugin['title']!);
                    }
                        : null,
                    style: ElevatedButton.styleFrom(
                      backgroundColor: isActive ? Colors.blueAccent : Colors.grey.shade300,
                    ),
                    child: Text(isActive ? "Open" : "Coming Soon"),
                  ),
                ],
              ),
            ),
          );
        },
      ),
    );
  }

  void _navigateToFeature(BuildContext context, String featureTitle) {
    switch (featureTitle) {
      case 'Text to Image':
        Navigator.push(context, MaterialPageRoute(builder: (_) => const TextToImageScreen()));
        break;
      case 'Resume Writer':
        Navigator.push(context, MaterialPageRoute(builder: (_) => const ResumeFormScreen()));
        break;
      case 'Blog Writer':
        Navigator.push(context, MaterialPageRoute(builder: (_) => const BlogWriterScreen()));
        break;
      default:
      // Do nothing or show a toast/snackbar for unavailable features
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('This feature is coming soon!')),
        );
    }
  }
}
