
import 'dart:typed_data';

import 'package:flutter/material.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:pdf/pdf.dart';
import 'package:pdf/widgets.dart' as pw;
import 'package:printing/printing.dart';

class ResumeBuilderScreen extends StatefulWidget {
  const ResumeBuilderScreen({super.key});

  @override
  State<ResumeBuilderScreen> createState() =>
      _ResumeBuilderScreenState();
}

class _ResumeBuilderScreenState extends State<ResumeBuilderScreen> {
  final _formKey = GlobalKey<FormState>();

  final nameController = TextEditingController();
  final emailController = TextEditingController();
  final phoneController = TextEditingController();
  final objectiveController = TextEditingController();
  final collegeController = TextEditingController();
  final degreeController = TextEditingController();
  final yearController = TextEditingController();
  final skillsController = TextEditingController();
  final projectsController = TextEditingController();
  final certificationsController = TextEditingController();

  final Color primary = const Color(0xFF6750A4);
  final Color background = const Color(0xFFF7F7FB);

  bool saving = false;
  bool pdfLoading = false;
  bool loading = true;

  @override
  void initState() {
    super.initState();
    loadResume();
  }

  @override
  void dispose() {
    nameController.dispose();
    emailController.dispose();
    phoneController.dispose();
    objectiveController.dispose();
    collegeController.dispose();
    degreeController.dispose();
    yearController.dispose();
    skillsController.dispose();
    projectsController.dispose();
    certificationsController.dispose();
    super.dispose();
  }

  Future<void> loadResume() async {
    final user = FirebaseAuth.instance.currentUser;
    if (user == null) {
      if (mounted) setState(() => loading = false);
      return;
    }

    emailController.text = user.email ?? '';

    try {
      final doc = await FirebaseFirestore.instance
          .collection('users')
          .doc(user.uid)
          .collection('resume')
          .doc('details')
          .get();

      if (!mounted) return;

      if (doc.exists) {
        final data = doc.data()!;

        nameController.text = data['name'] ?? '';
        emailController.text = data['email'] ?? user.email ?? '';
        phoneController.text = data['phone'] ?? '';
        objectiveController.text = data['objective'] ?? '';
        collegeController.text = data['college'] ?? '';
        degreeController.text = data['degree'] ?? '';
        yearController.text = data['year'] ?? '';
        skillsController.text = data['skills'] ?? '';
        projectsController.text = data['projects'] ?? '';
        certificationsController.text =
            data['certifications'] ?? '';
      } else {
        nameController.text = user.displayName ?? '';
        collegeController.text =
            'HINDUSTHAN INSTITUTE OF TECHNOLOGY';
        degreeController.text =
            'B.E Computer Science and Engineering';
        yearController.text = '3rd Year';
      }
    } catch (e) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Loading failed: $e')),
      );
    } finally {
      if (mounted) setState(() => loading = false);
    }
  }

  Future<void> saveResume() async {
    if (!_formKey.currentState!.validate()) return;

    final user = FirebaseAuth.instance.currentUser;
    if (user == null) return;

    setState(() => saving = true);

    try {
      await FirebaseFirestore.instance
          .collection('users')
          .doc(user.uid)
          .collection('resume')
          .doc('details')
          .set({
        'name': nameController.text.trim(),
        'email': emailController.text.trim(),
        'phone': phoneController.text.trim(),
        'objective': objectiveController.text.trim(),
        'college': collegeController.text.trim(),
        'degree': degreeController.text.trim(),
        'year': yearController.text.trim(),
        'skills': skillsController.text.trim(),
        'projects': projectsController.text.trim(),
        'certifications': certificationsController.text.trim(),
        'updatedAt': FieldValue.serverTimestamp(),
      }, SetOptions(merge: true));

      if (!mounted) return;

      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Resume saved successfully!'),
        ),
      );
    } catch (e) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Save failed: $e')),
      );
    } finally {
      if (mounted) setState(() => saving = false);
    }
  }

  Future<Uint8List> buildResumePdf(PdfPageFormat format) async {
    final pdf = pw.Document();

    final name = nameController.text.trim();
    final email = emailController.text.trim();
    final phone = phoneController.text.trim();

    pdf.addPage(
      pw.MultiPage(
        pageFormat: format,
        margin: const pw.EdgeInsets.all(40),
        build: (context) => [
          pw.Center(
            child: pw.Text(
              name.isEmpty ? 'My Resume' : name,
              style: pw.TextStyle(
                fontSize: 26,
                fontWeight: pw.FontWeight.bold,
              ),
            ),
          ),
          pw.SizedBox(height: 8),
          pw.Center(
            child: pw.Text(
              [
                if (email.isNotEmpty) email,
                if (phone.isNotEmpty) phone,
              ].join(' | '),
              style: const pw.TextStyle(fontSize: 10),
            ),
          ),
          pw.SizedBox(height: 18),
          pw.Divider(thickness: 2),
          pdfSection('CAREER OBJECTIVE', objectiveController.text),
          pdfSection(
            'EDUCATION',
            [
              degreeController.text,
              collegeController.text,
              yearController.text,
            ].where((e) => e.trim().isNotEmpty).join('\n'),
          ),
          pdfSection('TECHNICAL SKILLS', skillsController.text),
          pdfSection('PROJECTS', projectsController.text),
          pdfSection(
            'CERTIFICATIONS & ACHIEVEMENTS',
            certificationsController.text,
          ),
          pw.SizedBox(height: 20),
          pw.Divider(),
          pw.Center(
            child: pw.Text(
              'Generated using My Digital Life',
              style: const pw.TextStyle(
                fontSize: 9,
                color: PdfColors.grey,
              ),
            ),
          ),
        ],
      ),
    );

    return pdf.save();
  }

  pw.Widget pdfSection(String heading, String content) {
    if (content.trim().isEmpty) return pw.SizedBox();

    return pw.Padding(
      padding: const pw.EdgeInsets.only(top: 16),
      child: pw.Column(
        crossAxisAlignment: pw.CrossAxisAlignment.start,
        children: [
          pw.Text(
            heading,
            style: pw.TextStyle(
              fontSize: 13,
              fontWeight: pw.FontWeight.bold,
              color: PdfColors.indigo,
            ),
          ),
          pw.SizedBox(height: 6),
          pw.Text(
            content.trim(),
            style: const pw.TextStyle(fontSize: 11),
          ),
        ],
      ),
    );
  }

  Future<void> previewPdf() async {
    if (!_formKey.currentState!.validate()) return;

    await Navigator.push(
      context,
      MaterialPageRoute(
        builder: (_) => Scaffold(
          appBar: AppBar(
            title: const Text('Resume PDF Preview'),
            backgroundColor: primary,
            foregroundColor: Colors.white,
          ),
          body: PdfPreview(
            build: buildResumePdf,
            allowPrinting: true,
            allowSharing: true,
            canChangePageFormat: false,
            pdfFileName: 'My_Resume.pdf',
          ),
        ),
      ),
    );
  }

  Future<void> downloadPdf() async {
    if (!_formKey.currentState!.validate()) return;

    setState(() => pdfLoading = true);

    try {
      final bytes = await buildResumePdf(PdfPageFormat.a4);

      await Printing.sharePdf(
        bytes: bytes,
        filename: 'My_Resume.pdf',
      );
    } catch (e) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('PDF download failed: $e')),
      );
    } finally {
      if (mounted) setState(() => pdfLoading = false);
    }
  }

  Future<void> printPdf() async {
    if (!_formKey.currentState!.validate()) return;

    try {
      await Printing.layoutPdf(
        onLayout: buildResumePdf,
        name: 'My_Resume.pdf',
      );
    } catch (e) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Print failed: $e')),
      );
    }
  }

  Widget buildField(
    String label,
    TextEditingController controller, {
    int lines = 1,
    bool required = false,
    TextInputType keyboard = TextInputType.text,
  }) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 13),
      child: TextFormField(
        controller: controller,
        maxLines: lines,
        keyboardType: keyboard,
        style: const TextStyle(fontSize: 13),
        decoration: InputDecoration(
          labelText: label,
          labelStyle: const TextStyle(fontSize: 12),
          alignLabelWithHint: lines > 1,
          filled: true,
          fillColor: Colors.white,
          contentPadding: const EdgeInsets.symmetric(
            horizontal: 13,
            vertical: 13,
          ),
          border: OutlineInputBorder(
            borderRadius: BorderRadius.circular(10),
          ),
          enabledBorder: OutlineInputBorder(
            borderRadius: BorderRadius.circular(10),
            borderSide: const BorderSide(
              color: Color(0xFFE8E6EF),
            ),
          ),
        ),
        validator: required
            ? (value) {
                if (value == null || value.trim().isEmpty) {
                  return 'Please enter $label';
                }

                if (label == 'Email' &&
                    !RegExp(r'^[^@\s]+@[^@\s]+\.[^@\s]+$')
                        .hasMatch(value.trim())) {
                  return 'Enter a valid email';
                }

                return null;
              }
            : null,
      ),
    );
  }

  Widget sectionTitle(String title, IconData icon) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 13, top: 8),
      child: Row(
        children: [
          Icon(icon, color: primary, size: 19),
          const SizedBox(width: 9),
          Text(
            title,
            style: const TextStyle(
              fontSize: 15,
              fontWeight: FontWeight.bold,
            ),
          ),
        ],
      ),
    );
  }

  Widget actionButton({
    required String label,
    required IconData icon,
    required VoidCallback? onPressed,
    bool filled = false,
    bool loading = false,
  }) {
    return SizedBox(
      height: 43,
      child: filled
          ? FilledButton.icon(
              onPressed: onPressed,
              icon: loading
                  ? const SizedBox(
                      height: 16,
                      width: 16,
                      child: CircularProgressIndicator(
                        strokeWidth: 2,
                        color: Colors.white,
                      ),
                    )
                  : Icon(icon, size: 17),
              label: Text(label, style: const TextStyle(fontSize: 12)),
              style: FilledButton.styleFrom(
                backgroundColor: primary,
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(9),
                ),
              ),
            )
          : OutlinedButton.icon(
              onPressed: onPressed,
              icon: Icon(icon, size: 17),
              label: Text(label, style: const TextStyle(fontSize: 12)),
              style: OutlinedButton.styleFrom(
                foregroundColor: primary,
                side: BorderSide(color: primary.withValues(alpha: 0.4)),
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(9),
                ),
              ),
            ),
    );
  }

  Widget sectionCard({
    required String title,
    required IconData icon,
    required List<Widget> children,
  }) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(16),
      margin: const EdgeInsets.only(bottom: 14),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(13),
        border: Border.all(color: const Color(0xFFEAE8F0)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          sectionTitle(title, icon),
          ...children,
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: background,
      appBar: AppBar(
        title: const Text(
          'Resume Builder',
          style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
        ),
        backgroundColor: Colors.white,
        surfaceTintColor: Colors.white,
        elevation: 0,
      ),
      body: loading
          ? const Center(child: CircularProgressIndicator())
          : Center(
              child: ConstrainedBox(
                constraints: const BoxConstraints(maxWidth: 850),
                child: SingleChildScrollView(
                  padding: const EdgeInsets.all(18),
                  child: Form(
                    key: _formKey,
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        const Text(
                          'Create Your Professional Resume',
                          style: TextStyle(
                            fontSize: 20,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                        const SizedBox(height: 5),
                        const Text(
                          'Enter your details and generate your resume PDF.',
                          style: TextStyle(
                            fontSize: 12,
                            color: Colors.black54,
                          ),
                        ),
                        const SizedBox(height: 18),

                        sectionCard(
                          title: 'Personal Details',
                          icon: Icons.person_outline,
                          children: [
                            buildField(
                              'Full Name',
                              nameController,
                              required: true,
                            ),
                            buildField(
                              'Email',
                              emailController,
                              required: true,
                              keyboard: TextInputType.emailAddress,
                            ),
                            buildField(
                              'Phone Number',
                              phoneController,
                              keyboard: TextInputType.phone,
                            ),
                          ],
                        ),

                        sectionCard(
                          title: 'Career Objective',
                          icon: Icons.flag_outlined,
                          children: [
                            buildField(
                              'Career Objective',
                              objectiveController,
                              lines: 3,
                            ),
                          ],
                        ),

                        sectionCard(
                          title: 'Education',
                          icon: Icons.school_outlined,
                          children: [
                            buildField('College Name', collegeController),
                            buildField('Degree', degreeController),
                            buildField('Current Year', yearController),
                          ],
                        ),

                        sectionCard(
                          title: 'Technical Skills',
                          icon: Icons.code,
                          children: [
                            buildField(
                              'Skills (comma separated)',
                              skillsController,
                              lines: 2,
                            ),
                          ],
                        ),

                        sectionCard(
                          title: 'Projects',
                          icon: Icons.folder_outlined,
                          children: [
                            buildField(
                              'Project Name and Description',
                              projectsController,
                              lines: 4,
                            ),
                          ],
                        ),

                        sectionCard(
                          title: 'Certifications & Achievements',
                          icon: Icons.workspace_premium_outlined,
                          children: [
                            buildField(
                              'Certifications',
                              certificationsController,
                              lines: 3,
                            ),
                          ],
                        ),

                        const SizedBox(height: 5),
                        actionButton(
                          label: saving ? 'Saving...' : 'Save Resume',
                          icon: Icons.save_outlined,
                          onPressed: saving ? null : saveResume,
                          filled: true,
                          loading: saving,
                        ),
                        const SizedBox(height: 10),
                        actionButton(
                          label: 'Preview Resume PDF',
                          icon: Icons.preview_outlined,
                          onPressed: previewPdf,
                        ),
                        const SizedBox(height: 10),
                        actionButton(
                          label: pdfLoading
                              ? 'Preparing PDF...'
                              : 'Download / Share PDF',
                          icon: Icons.download_outlined,
                          onPressed: pdfLoading ? null : downloadPdf,
                          filled: true,
                          loading: pdfLoading,
                        ),
                        const SizedBox(height: 10),
                        actionButton(
                          label: 'Print Resume',
                          icon: Icons.print_outlined,
                          onPressed: printPdf,
                        ),
                        const SizedBox(height: 25),
                      ],
                    ),
                  ),
                ),
              ),
            ),
    );
  }
}
