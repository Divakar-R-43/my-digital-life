
import 'package:flutter/material.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:cloud_firestore/cloud_firestore.dart';

class ProfileScreen extends StatefulWidget {
  const ProfileScreen({super.key});

  @override
  State<ProfileScreen> createState() => _ProfileScreenState();
}

class _ProfileScreenState extends State<ProfileScreen> {
  final _formKey = GlobalKey<FormState>();

  final nameController = TextEditingController(text: 'DIVAKAR R');
  final collegeController = TextEditingController(
    text: 'HINDUSTHAN INSTITUTE OF TECHNOLOGY',
  );
  final degreeController = TextEditingController(
    text: 'B.E Computer Science and Engineering',
  );
  final yearController = TextEditingController(text: '3rd Year');
  final careerController = TextEditingController(
    text: 'Software Developer, Web Developer',
  );
  final aboutController = TextEditingController();

  bool isLoading = true;
  bool isSaving = false;

  final user = FirebaseAuth.instance.currentUser;

  DocumentReference<Map<String, dynamic>> get profileRef =>
      FirebaseFirestore.instance
          .collection('users')
          .doc(user!.uid)
          .collection('profile')
          .doc('details');

  @override
  void initState() {
    super.initState();
    loadProfile();
  }

  Future<void> loadProfile() async {
    try {
      if (user == null) return;

      final snapshot = await profileRef.get();

      if (snapshot.exists) {
        final data = snapshot.data()!;

        nameController.text = data['name'] ?? '';
        collegeController.text = data['college'] ?? '';
        degreeController.text = data['degree'] ?? '';
        yearController.text = data['year'] ?? '';
        careerController.text = data['careerGoal'] ?? '';
        aboutController.text = data['about'] ?? '';
      }
    } catch (e) {
      showMessage('Unable to load profile.');
    } finally {
      if (mounted) {
        setState(() => isLoading = false);
      }
    }
  }

  Future<void> saveProfile() async {
    if (!_formKey.currentState!.validate()) return;

    if (user == null) {
      showMessage('Please login first.');
      return;
    }

    setState(() => isSaving = true);

    try {
      await profileRef.set({
        'name': nameController.text.trim(),
        'college': collegeController.text.trim(),
        'degree': degreeController.text.trim(),
        'year': yearController.text.trim(),
        'careerGoal': careerController.text.trim(),
        'about': aboutController.text.trim(),
        'email': user!.email,
        'updatedAt': FieldValue.serverTimestamp(),
      }, SetOptions(merge: true));

      showMessage('Profile saved successfully!');
    } catch (e) {
      showMessage('Unable to save profile. Please try again.');
    } finally {
      if (mounted) {
        setState(() => isSaving = false);
      }
    }
  }

  void showMessage(String message) {
    if (!mounted) return;
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(message),
        behavior: SnackBarBehavior.floating,
      ),
    );
  }

  Widget buildField({
    required String label,
    required IconData icon,
    required TextEditingController controller,
    int maxLines = 1,
  }) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 13),
      child: TextFormField(
        controller: controller,
        maxLines: maxLines,
        style: const TextStyle(fontSize: 13),
        validator: (value) {
          if (value == null || value.trim().isEmpty) {
            return 'Please enter $label';
          }
          return null;
        },
        decoration: InputDecoration(
          labelText: label,
          labelStyle: const TextStyle(fontSize: 12),
          prefixIcon: Icon(icon, size: 19),
          prefixIconConstraints: const BoxConstraints(
            minWidth: 43,
          ),
          contentPadding: const EdgeInsets.symmetric(
            horizontal: 12,
            vertical: 13,
          ),
          filled: true,
          fillColor: const Color(0xFFF8F8FC),
          border: OutlineInputBorder(
            borderRadius: BorderRadius.circular(9),
            borderSide: BorderSide.none,
          ),
          enabledBorder: OutlineInputBorder(
            borderRadius: BorderRadius.circular(9),
            borderSide: const BorderSide(
              color: Color(0xFFE9E8F0),
            ),
          ),
          focusedBorder: OutlineInputBorder(
            borderRadius: BorderRadius.circular(9),
            borderSide: const BorderSide(
              color: Color(0xFF6558C8),
              width: 1.3,
            ),
          ),
        ),
      ),
    );
  }

  @override
  void dispose() {
    nameController.dispose();
    collegeController.dispose();
    degreeController.dispose();
    yearController.dispose();
    careerController.dispose();
    aboutController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    if (isLoading) {
      return const Scaffold(
        body: Center(child: CircularProgressIndicator()),
      );
    }

    return Scaffold(
      backgroundColor: const Color(0xFFF8F9FC),
      appBar: AppBar(
        title: const Text('My Profile'),
        backgroundColor: Colors.white,
        elevation: 0,
      ),
      body: LayoutBuilder(
        builder: (context, constraints) {
          final isMobile = constraints.maxWidth < 600;

          return SingleChildScrollView(
            padding: EdgeInsets.symmetric(
              horizontal: isMobile ? 14 : 25,
              vertical: 20,
            ),
            child: Center(
              child: ConstrainedBox(
                constraints: const BoxConstraints(maxWidth: 760),
                child: Container(
                  padding: EdgeInsets.all(isMobile ? 17 : 25),
                  decoration: BoxDecoration(
                    color: Colors.white,
                    borderRadius: BorderRadius.circular(14),
                    border: Border.all(
                      color: const Color(0xFFECECF2),
                    ),
                  ),
                  child: Form(
                    key: _formKey,
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.stretch,
                      children: [
                        const Center(
                          child: CircleAvatar(
                            radius: 34,
                            backgroundColor: Color(0xFFF0EDFF),
                            child: Icon(
                              Icons.person_outline,
                              size: 37,
                              color: Color(0xFF6558C8),
                            ),
                          ),
                        ),
                        const SizedBox(height: 12),
                        const Text(
                          'Personal Information',
                          textAlign: TextAlign.center,
                          style: TextStyle(
                            fontSize: 19,
                            fontWeight: FontWeight.w700,
                            color: Color(0xFF29283A),
                          ),
                        ),
                        const SizedBox(height: 5),
                        const Text(
                          'Manage your profile details',
                          textAlign: TextAlign.center,
                          style: TextStyle(
                            fontSize: 12,
                            color: Color(0xFF858595),
                          ),
                        ),
                        const SizedBox(height: 23),

                        buildField(
                          label: 'Full Name',
                          icon: Icons.person_outline,
                          controller: nameController,
                        ),
                        buildField(
                          label: 'College Name',
                          icon: Icons.school_outlined,
                          controller: collegeController,
                        ),
                        buildField(
                          label: 'Degree',
                          icon: Icons.workspace_premium_outlined,
                          controller: degreeController,
                        ),
                        buildField(
                          label: 'Current Year',
                          icon: Icons.calendar_today_outlined,
                          controller: yearController,
                        ),

                        Padding(
                          padding: const EdgeInsets.only(bottom: 13),
                          child: TextFormField(
                            initialValue: user?.email ?? '',
                            readOnly: true,
                            style: const TextStyle(fontSize: 13),
                            decoration: InputDecoration(
                              labelText: 'Account Email',
                              labelStyle:
                                  const TextStyle(fontSize: 12),
                              prefixIcon: const Icon(
                                Icons.email_outlined,
                                size: 19,
                              ),
                              prefixIconConstraints:
                                  const BoxConstraints(minWidth: 43),
                              contentPadding:
                                  const EdgeInsets.symmetric(
                                horizontal: 12,
                                vertical: 13,
                              ),
                              filled: true,
                              fillColor: const Color(0xFFF0F0F3),
                              border: OutlineInputBorder(
                                borderRadius: BorderRadius.circular(9),
                                borderSide: BorderSide.none,
                              ),
                            ),
                          ),
                        ),

                        buildField(
                          label: 'Career Goals',
                          icon: Icons.work_outline,
                          controller: careerController,
                        ),
                        buildField(
                          label: 'About Me',
                          icon: Icons.info_outline,
                          controller: aboutController,
                          maxLines: 3,
                        ),

                        const SizedBox(height: 5),
                        SizedBox(
                          height: 43,
                          child: FilledButton.icon(
                            onPressed: isSaving ? null : saveProfile,
                            icon: isSaving
                                ? const SizedBox(
                                    width: 16,
                                    height: 16,
                                    child: CircularProgressIndicator(
                                      strokeWidth: 2,
                                      color: Colors.white,
                                    ),
                                  )
                                : const Icon(
                                    Icons.save_outlined,
                                    size: 18,
                                  ),
                            label: Text(
                              isSaving ? 'Saving...' : 'Save Profile',
                              style: const TextStyle(fontSize: 13),
                            ),
                            style: FilledButton.styleFrom(
                              backgroundColor:
                                  const Color(0xFF6558C8),
                              shape: RoundedRectangleBorder(
                                borderRadius:
                                    BorderRadius.circular(9),
                              ),
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              ),
            ),
          );
        },
      ),
    );
  }
}
