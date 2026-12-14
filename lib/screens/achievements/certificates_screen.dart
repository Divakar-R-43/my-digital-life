
import 'package:flutter/material.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:url_launcher/url_launcher.dart';

class CertificatesScreen extends StatefulWidget {
  const CertificatesScreen({super.key});

  @override
  State<CertificatesScreen> createState() =>
      _CertificatesScreenState();
}

class _CertificatesScreenState extends State<CertificatesScreen> {
  static const Color primary = Color(0xFF6C63C7);
  static const Color background = Color(0xFFF7F7FB);

  final CollectionReference<Map<String, dynamic>> certificates =
      FirebaseFirestore.instance.collection('users');

  String get userId => FirebaseAuth.instance.currentUser!.uid;

  CollectionReference<Map<String, dynamic>> get certificateCollection =>
      certificates.doc(userId).collection('certificates');

  String formatDate(DateTime date) {
    return '${date.day.toString().padLeft(2, '0')}/'
        '${date.month.toString().padLeft(2, '0')}/'
        '${date.year}';
  }

  Future<void> showCertificateDialog({
    DocumentSnapshot<Map<String, dynamic>>? document,
  }) async {
    final data = document?.data();

    final nameController =
        TextEditingController(text: data?['name'] ?? '');
    final platformController =
        TextEditingController(text: data?['platform'] ?? '');
    final urlController =
        TextEditingController(text: data?['url'] ?? '');

    DateTime selectedDate =
        (data?['completedAt'] as Timestamp?)?.toDate() ??
            DateTime.now();

    final formKey = GlobalKey<FormState>();

    final result = await showDialog<Map<String, dynamic>>(
      context: context,
      builder: (dialogContext) {
        return StatefulBuilder(
          builder: (context, setDialogState) {
            return AlertDialog(
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(14),
              ),
              title: Text(
                document == null
                    ? 'Add Certificate'
                    : 'Edit Certificate',
                style: const TextStyle(
                  fontSize: 17,
                  fontWeight: FontWeight.w700,
                ),
              ),
              content: SingleChildScrollView(
                child: SizedBox(
                  width: 390,
                  child: Form(
                    key: formKey,
                    child: Column(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        _dialogField(
                          controller: nameController,
                          label: 'Course / Certificate Name',
                          icon: Icons.school_outlined,
                          validator: (value) {
                            if (value == null ||
                                value.trim().isEmpty) {
                              return 'Enter certificate name';
                            }
                            return null;
                          },
                        ),
                        const SizedBox(height: 11),
                        _dialogField(
                          controller: platformController,
                          label: 'Platform / Organization',
                          icon: Icons.business_outlined,
                          validator: (value) {
                            if (value == null ||
                                value.trim().isEmpty) {
                              return 'Enter platform name';
                            }
                            return null;
                          },
                        ),
                        const SizedBox(height: 11),
                        _dialogField(
                          controller: urlController,
                          label: 'Certificate URL (Optional)',
                          icon: Icons.link,
                          keyboardType: TextInputType.url,
                          validator: (value) {
                            final url = value?.trim() ?? '';

                            if (url.isNotEmpty) {
                              final uri = Uri.tryParse(url);
                              if (uri == null ||
                                  (uri.scheme != 'https' &&
                                      uri.scheme != 'http') ||
                                  uri.host.isEmpty) {
                                return 'Enter a valid HTTP/HTTPS URL';
                              }
                            }
                            return null;
                          },
                        ),
                        const SizedBox(height: 10),
                        Container(
                          decoration: BoxDecoration(
                            color: background,
                            borderRadius: BorderRadius.circular(9),
                          ),
                          child: ListTile(
                            dense: true,
                            contentPadding:
                                const EdgeInsets.symmetric(
                              horizontal: 10,
                            ),
                            leading: const Icon(
                              Icons.calendar_month_outlined,
                              color: primary,
                              size: 20,
                            ),
                            title: const Text(
                              'Completion Date',
                              style: TextStyle(fontSize: 12),
                            ),
                            subtitle: Text(
                              formatDate(selectedDate),
                              style: const TextStyle(fontSize: 12),
                            ),
                            trailing: const Icon(
                              Icons.edit_calendar_outlined,
                              size: 18,
                            ),
                            onTap: () async {
                              final picked = await showDatePicker(
                                context: context,
                                initialDate: selectedDate,
                                firstDate: DateTime(2000),
                                lastDate: DateTime.now(),
                              );

                              if (picked != null) {
                                setDialogState(() {
                                  selectedDate = picked;
                                });
                              }
                            },
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              ),
              actions: [
                TextButton(
                  onPressed: () =>
                      Navigator.pop(dialogContext),
                  child: const Text('Cancel'),
                ),
                FilledButton(
                  style: FilledButton.styleFrom(
                    backgroundColor: primary,
                  ),
                  onPressed: () {
                    if (!formKey.currentState!.validate()) {
                      return;
                    }

                    Navigator.pop(dialogContext, {
                      'name': nameController.text.trim(),
                      'platform': platformController.text.trim(),
                      'url': urlController.text.trim(),
                      'completedAt': Timestamp.fromDate(selectedDate),
                    });
                  },
                  child: Text(
                    document == null ? 'Save' : 'Update',
                  ),
                ),
              ],
            );
          },
        );
      },
    );

    nameController.dispose();
    platformController.dispose();
    urlController.dispose();

    if (result == null) return;

    try {
      if (document == null) {
        await certificateCollection.add({
          ...result,
          'createdAt': FieldValue.serverTimestamp(),
        });
      } else {
        await certificateCollection.doc(document.id).update(result);
      }

      if (!mounted) return;

      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(
            document == null
                ? 'Certificate saved successfully'
                : 'Certificate updated successfully',
          ),
        ),
      );
    } catch (e) {
      if (!mounted) return;

      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Error: $e')),
      );
    }
  }

  Widget _dialogField({
    required TextEditingController controller,
    required String label,
    required IconData icon,
    TextInputType? keyboardType,
    String? Function(String?)? validator,
  }) {
    return TextFormField(
      controller: controller,
      keyboardType: keyboardType,
      style: const TextStyle(fontSize: 13),
      decoration: InputDecoration(
        labelText: label,
        labelStyle: const TextStyle(fontSize: 12),
        prefixIcon: Icon(icon, size: 19),
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(9),
        ),
        contentPadding: const EdgeInsets.symmetric(
          horizontal: 12,
          vertical: 12,
        ),
      ),
      validator: validator,
    );
  }

  Future<void> deleteCertificate(String documentId) async {
    final confirm = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(13),
        ),
        title: const Text(
          'Delete Certificate?',
          style: TextStyle(fontSize: 16),
        ),
        content: const Text(
          'Are you sure you want to delete this certificate?',
          style: TextStyle(fontSize: 13),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context, false),
            child: const Text('Cancel'),
          ),
          FilledButton(
            style: FilledButton.styleFrom(
              backgroundColor: Colors.red,
            ),
            onPressed: () => Navigator.pop(context, true),
            child: const Text('Delete'),
          ),
        ],
      ),
    );

    if (confirm != true) return;

    try {
      await certificateCollection.doc(documentId).delete();

      if (!mounted) return;

      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Certificate deleted')),
      );
    } catch (e) {
      if (!mounted) return;

      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Error: $e')),
      );
    }
  }

  Future<void> openCertificate(String url) async {
    final uri = Uri.tryParse(url);

    if (uri == null ||
        (uri.scheme != 'https' && uri.scheme != 'http') ||
        uri.host.isEmpty) {
      return;
    }

    try {
      final launched = await launchUrl(
        uri,
        mode: LaunchMode.externalApplication,
      );

      if (!launched && mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text('Could not open certificate URL'),
          ),
        );
      }
    } catch (e) {
      if (!mounted) return;

      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Could not open certificate URL'),
        ),
      );
    }
  }

  Widget _emptyState() {
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(24),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Container(
              padding: const EdgeInsets.all(18),
              decoration: BoxDecoration(
                color: const Color(0xFFF0EEFF),
                borderRadius: BorderRadius.circular(16),
              ),
              child: const Icon(
                Icons.workspace_premium_outlined,
                size: 42,
                color: primary,
              ),
            ),
            const SizedBox(height: 14),
            const Text(
              'No Certificates Yet',
              style: TextStyle(
                fontSize: 18,
                fontWeight: FontWeight.w700,
                color: Color(0xFF25243A),
              ),
            ),
            const SizedBox(height: 6),
            const Text(
              'Add your course certificates and achievements here.',
              textAlign: TextAlign.center,
              style: TextStyle(
                fontSize: 12,
                color: Colors.black54,
              ),
            ),
            const SizedBox(height: 14),
            FilledButton.icon(
              onPressed: () => showCertificateDialog(),
              style: FilledButton.styleFrom(
                backgroundColor: primary,
              ),
              icon: const Icon(Icons.add, size: 17),
              label: const Text(
                'Add Certificate',
                style: TextStyle(fontSize: 12),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _certificateCard(
    DocumentSnapshot<Map<String, dynamic>> doc,
  ) {
    final data = doc.data() ?? {};

    final name = data['name']?.toString() ?? 'Certificate';
    final platform = data['platform']?.toString() ?? '';
    final url = data['url']?.toString() ?? '';
    final timestamp = data['completedAt'] as Timestamp?;
    final date = timestamp?.toDate();

    return Container(
      margin: const EdgeInsets.only(bottom: 10),
      padding: const EdgeInsets.all(13),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: const Color(0xFFEAE9F1)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Container(
                width: 36,
                height: 36,
                decoration: BoxDecoration(
                  color: const Color(0xFFF0EEFF),
                  borderRadius: BorderRadius.circular(9),
                ),
                child: const Icon(
                  Icons.workspace_premium_outlined,
                  color: primary,
                  size: 20,
                ),
              ),
              const SizedBox(width: 10),
              Expanded(
                child: Text(
                  name,
                  style: const TextStyle(
                    fontSize: 13,
                    fontWeight: FontWeight.w700,
                    color: Color(0xFF25243A),
                  ),
                ),
              ),
              PopupMenuButton<String>(
                tooltip: 'Certificate options',
                iconSize: 19,
                onSelected: (value) {
                  if (value == 'edit') {
                    showCertificateDialog(document: doc);
                  } else if (value == 'delete') {
                    deleteCertificate(doc.id);
                  }
                },
                itemBuilder: (context) => const [
                  PopupMenuItem(
                    value: 'edit',
                    child: Row(
                      children: [
                        Icon(Icons.edit_outlined, size: 17),
                        SizedBox(width: 8),
                        Text('Edit'),
                      ],
                    ),
                  ),
                  PopupMenuItem(
                    value: 'delete',
                    child: Row(
                      children: [
                        Icon(
                          Icons.delete_outline,
                          size: 17,
                          color: Colors.red,
                        ),
                        SizedBox(width: 8),
                        Text('Delete'),
                      ],
                    ),
                  ),
                ],
              ),
            ],
          ),
          const SizedBox(height: 11),
          Row(
            children: [
              const Icon(
                Icons.business_outlined,
                size: 15,
                color: Colors.black45,
              ),
              const SizedBox(width: 6),
              Expanded(
                child: Text(
                  platform,
                  style: const TextStyle(
                    fontSize: 12,
                    color: Color(0xFF555467),
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 7),
          Row(
            children: [
              const Icon(
                Icons.calendar_today_outlined,
                size: 14,
                color: Colors.black45,
              ),
              const SizedBox(width: 6),
              Text(
                'Completed: ${date == null ? 'Not available' : formatDate(date)}',
                style: const TextStyle(
                  fontSize: 11,
                  color: Colors.black54,
                ),
              ),
            ],
          ),
          if (url.isNotEmpty) ...[
            const SizedBox(height: 11),
            SizedBox(
              height: 34,
              child: OutlinedButton.icon(
                onPressed: () => openCertificate(url),
                style: OutlinedButton.styleFrom(
                  foregroundColor: primary,
                  side: const BorderSide(color: Color(0xFFDCD8F7)),
                  padding: const EdgeInsets.symmetric(horizontal: 11),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(8),
                  ),
                ),
                icon: const Icon(Icons.open_in_new, size: 14),
                label: const Text(
                  'View Certificate',
                  style: TextStyle(fontSize: 11),
                ),
              ),
            ),
          ],
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    if (FirebaseAuth.instance.currentUser == null) {
      return const Scaffold(
        backgroundColor: background,
        body: Center(
          child: Text(
            'Please login to view certificates',
            style: TextStyle(fontSize: 13),
          ),
        ),
      );
    }

    return Scaffold(
      backgroundColor: background,
      appBar: AppBar(
        backgroundColor: Colors.white,
        surfaceTintColor: Colors.white,
        elevation: 0,
        title: const Text(
          'Certificates & Achievements',
          style: TextStyle(
            fontSize: 17,
            fontWeight: FontWeight.w700,
            color: Color(0xFF25243A),
          ),
        ),
      ),
      floatingActionButton: FloatingActionButton.extended(
        onPressed: () => showCertificateDialog(),
        backgroundColor: primary,
        foregroundColor: Colors.white,
        elevation: 2,
        icon: const Icon(Icons.add, size: 18),
        label: const Text(
          'Add Certificate',
          style: TextStyle(fontSize: 12),
        ),
      ),
      body: StreamBuilder<QuerySnapshot<Map<String, dynamic>>>(
        stream: certificateCollection
            .orderBy('createdAt', descending: true)
            .snapshots(),
        builder: (context, snapshot) {
          if (snapshot.hasError) {
            return const Center(
              child: Text(
                'Something went wrong loading certificates',
                style: TextStyle(fontSize: 12),
              ),
            );
          }

          if (snapshot.connectionState == ConnectionState.waiting) {
            return const Center(
              child: CircularProgressIndicator(color: primary),
            );
          }

          final docs = snapshot.data?.docs ?? [];

          if (docs.isEmpty) return _emptyState();

          return Center(
            child: ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: 850),
              child: ListView(
                padding: const EdgeInsets.fromLTRB(16, 17, 16, 90),
                children: [
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      const Text(
                        'My Certificates',
                        style: TextStyle(
                          fontSize: 16,
                          fontWeight: FontWeight.w700,
                          color: Color(0xFF25243A),
                        ),
                      ),
                      Container(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 9,
                          vertical: 5,
                        ),
                        decoration: BoxDecoration(
                          color: const Color(0xFFF0EEFF),
                          borderRadius: BorderRadius.circular(20),
                        ),
                        child: Text(
                          '${docs.length} Certificate(s)',
                          style: const TextStyle(
                            fontSize: 10,
                            fontWeight: FontWeight.w600,
                            color: primary,
                          ),
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 12),
                  ...docs.map(_certificateCard),
                ],
              ),
            ),
          );
        },
      ),
    );
  }
}
