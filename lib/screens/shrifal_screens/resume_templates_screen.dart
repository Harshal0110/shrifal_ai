import 'package:flutter/material.dart';
import 'resume_form_screen.dart';

class ResumeTemplatesScreen extends StatelessWidget {
  const ResumeTemplatesScreen({super.key});

  static const List<_Template> templates = [
    _Template('Classic', 'assets/templates/classic.png'),
    _Template('Modern', 'assets/templates/modern.png'),
    _Template('Elegant', 'assets/templates/elegant.png'),
    _Template('Creative', 'assets/templates/creative.png'),
    _Template('Minimal', 'assets/templates/minimal.png'),
    _Template('Corporate', 'assets/templates/corporate.png'),
  ];

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Select Resume Template'),
      ),
      body: GridView.builder(
        padding: const EdgeInsets.all(16),
        gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
          crossAxisCount: 2,
          childAspectRatio: 3 / 4,
          crossAxisSpacing: 16,
          mainAxisSpacing: 16,
        ),
        itemCount: templates.length,
        itemBuilder: (context, index) {
          final template = templates[index];
          return GestureDetector(
            onTap: () {
              Navigator.push(
                context,
                MaterialPageRoute(
                  builder: (_) => ResumeFormScreen(),
                ),
              );
            },
            child: Card(
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(16),
              ),
              elevation: 4,
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Expanded(
                    child: Padding(
                      padding: const EdgeInsets.all(12.0),
                      child: Image.asset(
                        template.thumbnail,
                        fit: BoxFit.contain,
                      ),
                    ),
                  ),
                  const SizedBox(height: 12),
                  Text(
                    template.name,
                    style: const TextStyle(
                      fontWeight: FontWeight.bold,
                      fontSize: 16,
                    ),
                  ),
                  const SizedBox(height: 12),
                ],
              ),
            ),
          );
        },
      ),
    );
  }
}

class _Template {
  final String name;
  final String thumbnail;
  const _Template(this.name, this.thumbnail);
}
