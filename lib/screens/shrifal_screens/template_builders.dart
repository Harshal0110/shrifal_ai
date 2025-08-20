import 'dart:typed_data';  // <-- import for Uint8List
import 'package:pdf/widgets.dart' as pw;
import 'resume_templates.dart';

final Map<String, pw.Page Function({
required String name,
required String contact,
required String email,
required String education,
required String experience,
required String skills,
Uint8List? imageBytes,  // <-- add optional parameter here
})> templateBuilders = {
  'Classic': classicTemplatePage,
  'Modern': modernTemplatePage,
  'Elegant': elegantTemplatePage,
  'Creative': creativeTemplatePage,
  'Minimal': minimalTemplatePage,
  'Corporate': corporateTemplatePage,
};
