import 'package:pdf/widgets.dart' as pw;
import 'package:pdf/pdf.dart';
import 'dart:typed_data';



// Classic Template
pw.Page classicTemplatePage({
  required String name,
  required String contact,
  required String email,
  required String education,
  required String experience,
  required String skills,
  Uint8List? imageBytes,  // new param
}) {
  return pw.Page(
    margin: const pw.EdgeInsets.all(32),
    build: (context) => pw.Column(
      crossAxisAlignment: pw.CrossAxisAlignment.start,
      children: [
        if (imageBytes != null)
          pw.Center(
            child: pw.ClipOval(
              child: pw.Image(pw.MemoryImage(imageBytes), width: 100, height: 100, fit: pw.BoxFit.cover),
            ),
          ),
        pw.SizedBox(height: 12),
        pw.Text(name, style: pw.TextStyle(fontSize: 26, fontWeight: pw.FontWeight.bold)),
        pw.SizedBox(height: 8),
        pw.Text('Contact: $contact'),
        pw.Text('Email: $email'),
        pw.Divider(),
        pw.Text('Education', style: pw.TextStyle(fontSize: 20, fontWeight: pw.FontWeight.bold)),
        pw.Text(education),
        pw.SizedBox(height: 16),
        pw.Text('Experience', style: pw.TextStyle(fontSize: 20, fontWeight: pw.FontWeight.bold)),
        pw.Text(experience),
        pw.SizedBox(height: 16),
        pw.Text('Skills', style: pw.TextStyle(fontSize: 20, fontWeight: pw.FontWeight.bold)),
        pw.Text(skills),
      ],
    ),
  );
}

// Modern Template
pw.Page modernTemplatePage({
  required String name,
  required String contact,
  required String email,
  required String education,
  required String experience,
  required String skills,
  Uint8List? imageBytes,
}) {
  return pw.Page(
    margin: const pw.EdgeInsets.all(32),
    build: (context) => pw.Container(
      color: PdfColors.grey200,
      padding: const pw.EdgeInsets.all(24),
      child: pw.Column(
        crossAxisAlignment: pw.CrossAxisAlignment.start,
        children: [
          if (imageBytes != null)
            pw.Center(
              child: pw.ClipOval(
                child: pw.Image(pw.MemoryImage(imageBytes), width: 100, height: 100, fit: pw.BoxFit.cover),
              ),
            ),
          pw.SizedBox(height: 12),
          pw.Text(name, style: pw.TextStyle(fontSize: 28, fontWeight: pw.FontWeight.bold, color: PdfColors.blue)),
          pw.Divider(color: PdfColors.blue, thickness: 2),
          pw.Text('Contact: $contact', style: pw.TextStyle(color: PdfColor.fromInt(0xDD000000))),
          pw.Text('Email: $email', style: pw.TextStyle(color: PdfColor.fromInt(0xDD000000))),
          pw.SizedBox(height: 12),
          pw.Text('Education', style: pw.TextStyle(fontSize: 22, fontWeight: pw.FontWeight.bold, color: PdfColors.blue900)),
          pw.Text(education),
          pw.SizedBox(height: 14),
          pw.Text('Experience', style: pw.TextStyle(fontSize: 22, fontWeight: pw.FontWeight.bold, color: PdfColors.blue900)),
          pw.Text(experience),
          pw.SizedBox(height: 14),
          pw.Text('Skills', style: pw.TextStyle(fontSize: 22, fontWeight: pw.FontWeight.bold, color: PdfColors.blue900)),
          pw.Text(skills),
        ],
      ),
    ),
  );
}

// Minimal Template
pw.Page minimalTemplatePage({
  required String name,
  required String contact,
  required String email,
  required String education,
  required String experience,
  required String skills,
  Uint8List? imageBytes,
}) {
  return pw.Page(
    margin: const pw.EdgeInsets.all(40),
    build: (context) => pw.Column(
      crossAxisAlignment: pw.CrossAxisAlignment.start,
      children: [
        if (imageBytes != null)
          pw.Center(
            child: pw.ClipOval(
              child: pw.Image(pw.MemoryImage(imageBytes), width: 120, height: 120, fit: pw.BoxFit.cover),
            ),
          ),
        pw.SizedBox(height: 12),
        pw.Center(
          child: pw.Text(name, style: pw.TextStyle(fontSize: 30, fontWeight: pw.FontWeight.bold)),
        ),
        pw.SizedBox(height: 8),
        pw.Center(
          child: pw.Text('$contact | $email', style: pw.TextStyle(fontSize: 12, color: PdfColors.grey700)),
        ),
        pw.Divider(),
        pw.Text('Education', style: pw.TextStyle(fontSize: 18, fontWeight: pw.FontWeight.bold)),
        pw.Text(education),
        pw.SizedBox(height: 12),
        pw.Text('Experience', style: pw.TextStyle(fontSize: 18, fontWeight: pw.FontWeight.bold)),
        pw.Text(experience),
        pw.SizedBox(height: 12),
        pw.Text('Skills', style: pw.TextStyle(fontSize: 18, fontWeight: pw.FontWeight.bold)),
        pw.Text(skills),
      ],
    ),
  );
}

// Elegant Template
pw.Page elegantTemplatePage({
  required String name,
  required String contact,
  required String email,
  required String education,
  required String experience,
  required String skills,
  Uint8List? imageBytes,
}) {
  return pw.Page(
    margin: const pw.EdgeInsets.symmetric(horizontal: 40, vertical: 30),
    build: (context) => pw.Column(
      crossAxisAlignment: pw.CrossAxisAlignment.start,
      children: [
        if (imageBytes != null)
          pw.Center(
            child: pw.ClipOval(
              child: pw.Image(pw.MemoryImage(imageBytes), width: 110, height: 110, fit: pw.BoxFit.cover),
            ),
          ),
        pw.SizedBox(height: 12),
        pw.Text(name, style: pw.TextStyle(fontSize: 28, fontWeight: pw.FontWeight.bold, color: PdfColors.purple900)),
        pw.SizedBox(height: 6),
        pw.Text('Contact: $contact | Email: $email', style: pw.TextStyle(color: PdfColors.grey700)),
        pw.Divider(),
        pw.Text('Education', style: pw.TextStyle(fontSize: 20, fontWeight: pw.FontWeight.bold, color: PdfColors.purple700)),
        pw.Text(education),
        pw.SizedBox(height: 15),
        pw.Text('Experience', style: pw.TextStyle(fontSize: 20, fontWeight: pw.FontWeight.bold, color: PdfColors.purple700)),
        pw.Text(experience),
        pw.SizedBox(height: 15),
        pw.Text('Skills', style: pw.TextStyle(fontSize: 20, fontWeight: pw.FontWeight.bold, color: PdfColors.purple700)),
        pw.Text(skills),
      ],
    ),
  );
}

// Creative Template
pw.Page creativeTemplatePage({
  required String name,
  required String contact,
  required String email,
  required String education,
  required String experience,
  required String skills,
  Uint8List? imageBytes,
}) {
  return pw.Page(
    margin: const pw.EdgeInsets.all(24),
    build: (context) => pw.Stack(
      children: [
        pw.Positioned(
          left: 0,
          top: 0,
          bottom: 0,
          child: pw.Container(
            width: 20,
            color: PdfColors.teal300,
          ),
        ),
        pw.Padding(
          padding: const pw.EdgeInsets.only(left: 36),
          child: pw.Column(
            crossAxisAlignment: pw.CrossAxisAlignment.start,
            children: [
              if (imageBytes != null)
                pw.Center(
                  child: pw.ClipOval(
                    child: pw.Image(pw.MemoryImage(imageBytes), width: 90, height: 90, fit: pw.BoxFit.cover),
                  ),
                ),
              pw.SizedBox(height: 10),
              pw.Text(name, style: pw.TextStyle(fontSize: 26, fontWeight: pw.FontWeight.bold)),
              pw.SizedBox(height: 8),
              pw.Text('Contact: $contact'),
              pw.Text('Email: $email'),
              pw.Divider(),
              pw.Text('Education', style: pw.TextStyle(fontSize: 20, fontWeight: pw.FontWeight.bold)),
              pw.Text(education),
              pw.SizedBox(height: 12),
              pw.Text('Experience', style: pw.TextStyle(fontSize: 20, fontWeight: pw.FontWeight.bold)),
              pw.Text(experience),
              pw.SizedBox(height: 12),
              pw.Text('Skills', style: pw.TextStyle(fontSize: 20, fontWeight: pw.FontWeight.bold)),
              pw.Text(skills),
            ],
          ),
        ),
      ],
    ),
  );
}

// Corporate Template
pw.Page corporateTemplatePage({
  required String name,
  required String contact,
  required String email,
  required String education,
  required String experience,
  required String skills,
  Uint8List? imageBytes,
}) {
  return pw.Page(
    margin: const pw.EdgeInsets.symmetric(horizontal: 36, vertical: 30),
    build: (context) => pw.Column(
      crossAxisAlignment: pw.CrossAxisAlignment.start,
      children: [
        pw.Row(
          mainAxisAlignment: pw.MainAxisAlignment.spaceBetween,
          children: [
            pw.Text(name, style: pw.TextStyle(fontSize: 28, fontWeight: pw.FontWeight.bold, color: PdfColors.blue900)),
            if (imageBytes != null)
              pw.Container(
                width: 80,
                height: 80,
                decoration: const pw.BoxDecoration(shape: pw.BoxShape.circle),
                child: pw.ClipOval(
                  child: pw.Image(pw.MemoryImage(imageBytes), fit: pw.BoxFit.cover),
                ),
              )
            else
              pw.Container(width: 80, height: 80, color: PdfColors.blue200), // fallback placeholder
          ],
        ),
        pw.SizedBox(height: 12),
        pw.Text('Contact: $contact', style: pw.TextStyle(color: PdfColors.grey800)),
        pw.Text('Email: $email', style: pw.TextStyle(color: PdfColors.grey800)),
        pw.Divider(),
        pw.Text('Education', style: pw.TextStyle(fontSize: 20, fontWeight: pw.FontWeight.bold, color: PdfColors.blue800)),
        pw.Text(education),
        pw.SizedBox(height: 14),
        pw.Text('Experience', style: pw.TextStyle(fontSize: 20, fontWeight: pw.FontWeight.bold, color: PdfColors.blue800)),
        pw.Text(experience),
        pw.SizedBox(height: 14),
        pw.Text('Skills', style: pw.TextStyle(fontSize: 20, fontWeight: pw.FontWeight.bold, color: PdfColors.blue800)),
        pw.Text(skills),
      ],
    ),
  );
}
