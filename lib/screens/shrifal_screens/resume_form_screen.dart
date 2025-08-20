import 'dart:typed_data';
import 'package:flutter/material.dart';
import 'package:image_picker/image_picker.dart';  // Add this for image picking
import 'resume_templates_preview_screen.dart';

// Define this model to pass data cleanly, add imageBytes field
class ResumeData {
  final String name;
  final String contact;
  final String email;
  final String education;
  final String experience;
  final String skills;
  final Uint8List? imageBytes;

  ResumeData({
    required this.name,
    required this.contact,
    required this.email,
    required this.education,
    required this.experience,
    required this.skills,
    this.imageBytes,
  });
}

class ResumeFormScreen extends StatefulWidget {
  final String? templateName;  // <-- nullable
  const ResumeFormScreen({super.key, this.templateName});

  @override
  State<ResumeFormScreen> createState() => _ResumeFormScreenState();
}

class _ResumeFormScreenState extends State<ResumeFormScreen> {
  final _formKey = GlobalKey<FormState>();

  final TextEditingController nameController = TextEditingController();
  final TextEditingController contactController = TextEditingController();
  final TextEditingController emailController = TextEditingController();
  final TextEditingController educationController = TextEditingController();
  final TextEditingController experienceController = TextEditingController();
  final TextEditingController skillsController = TextEditingController();

  Uint8List? _imageBytes;

  @override
  void dispose() {
    nameController.dispose();
    contactController.dispose();
    emailController.dispose();
    educationController.dispose();
    experienceController.dispose();
    skillsController.dispose();
    super.dispose();
  }

  Future<void> _pickImage() async {
    final picker = ImagePicker();
    final picked = await picker.pickImage(source: ImageSource.gallery);
    if (picked != null) {
      final bytes = await picked.readAsBytes();
      setState(() {
        _imageBytes = bytes;
      });
    }
  }

  void _onSubmit() {
    if (!_formKey.currentState!.validate()) return;

    final resumeData = ResumeData(
      name: nameController.text.trim(),
      contact: contactController.text.trim(),
      email: emailController.text.trim(),
      education: educationController.text.trim(),
      experience: experienceController.text.trim(),
      skills: skillsController.text.trim(),
      imageBytes: _imageBytes,
    );

    Navigator.push(
      context,
      MaterialPageRoute(
        builder: (_) => ResumeTemplatesPreviewScreen(resumeData: resumeData),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Enter Resume Details')),
      body: Padding(
        padding: const EdgeInsets.all(16),
        child: Form(
          key: _formKey,
          child: ListView(
            children: [
              GestureDetector(
                onTap: _pickImage,
                child: Center(
                  child: CircleAvatar(
                    radius: 50,
                    backgroundColor: Colors.grey[300],
                    backgroundImage:
                    _imageBytes != null ? MemoryImage(_imageBytes!) : null,
                    child: _imageBytes == null
                        ? const Icon(Icons.add_a_photo, size: 50, color: Colors.white)
                        : null,
                  ),
                ),
              ),
              const SizedBox(height: 20),
              _buildTextField(nameController, 'Full Name', 'Enter your full name'),
              _buildTextField(contactController, 'Contact Number', 'Enter your phone number', keyboardType: TextInputType.phone),
              _buildTextField(emailController, 'Email', 'Enter your email', keyboardType: TextInputType.emailAddress),
              _buildTextField(educationController, 'Education', 'Brief your education background', maxLines: 3),
              _buildTextField(experienceController, 'Experience', 'Summarize your work experience', maxLines: 3),
              _buildTextField(skillsController, 'Skills', 'List your skills', maxLines: 2),
              const SizedBox(height: 20),
              ElevatedButton.icon(
                icon: const Icon(Icons.arrow_forward),
                label: const Text('Preview Templates'),
                onPressed: _onSubmit,
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildTextField(TextEditingController controller, String label, String hint,
      {int maxLines = 1, TextInputType keyboardType = TextInputType.text}) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 16),
      child: TextFormField(
        controller: controller,
        maxLines: maxLines,
        keyboardType: keyboardType,
        validator: (value) {
          if (value == null || value.trim().isEmpty) {
            return '$label is required';
          }
          return null;
        },
        decoration: InputDecoration(
          labelText: label,
          hintText: hint,
          border: const OutlineInputBorder(),
        ),
      ),
    );
  }
}
