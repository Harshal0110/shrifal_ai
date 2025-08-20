import 'package:flutter/material.dart';
import 'package:pdf/widgets.dart' as pw;
import 'package:printing/printing.dart';

import 'template_builders.dart'; // your map of template builders
import 'resume_form_screen.dart'; // for ResumeData model

class ResumeTemplatesPreviewScreen extends StatelessWidget {
  final ResumeData resumeData;

  const ResumeTemplatesPreviewScreen({super.key, required this.resumeData});

  @override
  Widget build(BuildContext context) {
    final templates = templateBuilders.keys.toList();

    return Scaffold(
      appBar: AppBar(title: const Text('Preview Templates')),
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
          final templateName = templates[index];
          return GestureDetector(
            onTap: () => _previewPdf(context, templateName),
            child: Card(
              shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(16)),
              elevation: 4,
              child: Center(
                child: Text(templateName, style: const TextStyle(
                    fontSize: 18, fontWeight: FontWeight.bold)),
              ),
            ),
          );
        },
      ),
    );
  }

  Future<void> _previewPdf(BuildContext context, String templateName) async {
    final pdf = pw.Document();

    final builder = templateBuilders[templateName];
    if (builder == null) {
      throw Exception('Template builder not found for $templateName');
    }

    pdf.addPage(builder(
      name: resumeData.name,
      contact: resumeData.contact,
      email: resumeData.email,
      education: resumeData.education,
      experience: resumeData.experience,
      skills: resumeData.skills,
      imageBytes: resumeData.imageBytes, // pass image from resumeData
    ));


    await Printing.layoutPdf(onLayout: (format) => pdf.save());
  }

}