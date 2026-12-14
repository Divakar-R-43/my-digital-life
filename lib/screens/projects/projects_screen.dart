
import 'package:flutter/material.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:cloud_firestore/cloud_firestore.dart';

class ProjectsScreen extends StatefulWidget {
  const ProjectsScreen({super.key});

  @override
  State<ProjectsScreen> createState() => _ProjectsScreenState();
}

class _ProjectsScreenState extends State<ProjectsScreen> {
  final user = FirebaseAuth.instance.currentUser;

  final nameController = TextEditingController();
  final descriptionController = TextEditingController();
  final technologiesController = TextEditingController();
  final githubController = TextEditingController();
  final demoController = TextEditingController();

  CollectionReference<Map<String, dynamic>> get projectsRef {
    return FirebaseFirestore.instance
        .collection('users')
        .doc(user!.uid)
        .collection('projects');
  }

  @override
  void dispose() {
    nameController.dispose();
    descriptionController.dispose();
    technologiesController.dispose();
    githubController.dispose();
    demoController.dispose();
    super.dispose();
  }

  void showMessage(String message) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Text(message)),
    );
  }

  Future<void> showProjectDialog({
    String? documentId,
    Map<String, dynamic>? project,
  }) async {
    nameController.text = project?['name'] ?? '';
    descriptionController.text = project?['description'] ?? '';
    technologiesController.text = project?['technologies'] ?? '';
    githubController.text = project?['github'] ?? '';
    demoController.text = project?['demo'] ?? '';

    final formKey = GlobalKey<FormState>();

    await showDialog(
      context: context,
      builder: (dialogContext) {
        return AlertDialog(
          title: Text(
            documentId == null ? 'Add New Project' : 'Edit Project',
          ),
          content: SizedBox(
            width: 450,
            child: SingleChildScrollView(
              child: Form(
                key: formKey,
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    buildInput(nameController, 'Project Name'),
                    buildInput(
                      descriptionController,
                      'Project Description',
                      maxLines: 3,
                    ),
                    buildInput(
                      technologiesController,
                      'Technologies Used',
                    ),
                    buildInput(
                      githubController,
                      'GitHub Repository URL',
                    ),
                    buildInput(
                      demoController,
                      'Live Demo URL',
                    ),
                  ],
                ),
              ),
            ),
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(dialogContext),
              child: const Text('Cancel'),
            ),
            ElevatedButton(
              onPressed: () async {
                if (!formKey.currentState!.validate()) return;

                final data = {
                  'name': nameController.text.trim(),
                  'description': descriptionController.text.trim(),
                  'technologies': technologiesController.text.trim(),
                  'github': githubController.text.trim(),
                  'demo': demoController.text.trim(),
                  'updatedAt': FieldValue.serverTimestamp(),
                };

                try {
                  if (documentId == null) {
                    await projectsRef.add({
                      ...data,
                      'createdAt': FieldValue.serverTimestamp(),
                    });
                  } else {
                    await projectsRef.doc(documentId).update(data);
                  }

                  if (!mounted) return;

                  Navigator.pop(dialogContext);
                  showMessage('Project saved successfully!');
                } catch (e) {
                  showMessage('Unable to save project.');
                }
              },
              child: const Text('Save'),
            ),
          ],
        );
      },
    );
  }

  Widget buildInput(
    TextEditingController controller,
    String label, {
    int maxLines = 1,
  }) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 14),
      child: TextFormField(
        controller: controller,
        maxLines: maxLines,
        validator: (value) {
          if (label == 'Project Name' &&
              (value == null || value.trim().isEmpty)) {
            return 'Project name is required';
          }
          return null;
        },
        decoration: InputDecoration(
          labelText: label,
          border: OutlineInputBorder(
            borderRadius: BorderRadius.circular(10),
          ),
        ),
      ),
    );
  }

  Future<void> deleteProject(String id) async {
    final confirm = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Delete Project?'),
        content: const Text(
          'Are you sure you want to delete this project?',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context, false),
            child: const Text('Cancel'),
          ),
          ElevatedButton(
            onPressed: () => Navigator.pop(context, true),
            child: const Text('Delete'),
          ),
        ],
      ),
    );

    if (confirm != true) return;

    try {
      await projectsRef.doc(id).delete();
      showMessage('Project deleted.');
    } catch (e) {
      showMessage('Unable to delete project.');
    }
  }

  Widget projectCard(
    String id,
    Map<String, dynamic> project,
  ) {
    return Card(
      color: Colors.white,
      elevation: 1,
      margin: const EdgeInsets.only(bottom: 16),
      child: Padding(
        padding: const EdgeInsets.all(20),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                const Icon(
                  Icons.code,
                  color: Color(0xFF635BFF),
                  size: 30,
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: Text(
                    project['name'] ?? 'Untitled Project',
                    style: const TextStyle(
                      fontSize: 19,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                ),
                IconButton(
                  tooltip: 'Edit',
                  onPressed: () => showProjectDialog(
                    documentId: id,
                    project: project,
                  ),
                  icon: const Icon(Icons.edit_outlined),
                ),
                IconButton(
                  tooltip: 'Delete',
                  onPressed: () => deleteProject(id),
                  icon: const Icon(
                    Icons.delete_outline,
                    color: Colors.red,
                  ),
                ),
              ],
            ),
            const SizedBox(height: 12),
            Text(project['description'] ?? ''),
            const SizedBox(height: 12),
            Text(
              'Technologies: ${project['technologies'] ?? ''}',
              style: const TextStyle(
                color: Color(0xFF635BFF),
                fontWeight: FontWeight.w600,
              ),
            ),
            if ((project['github'] ?? '').toString().isNotEmpty)
              TextButton.icon(
                onPressed: () {
                  showMessage('GitHub: ${project['github']}');
                },
                icon: const Icon(Icons.link),
                label: const Text('GitHub Repository'),
              ),
            if ((project['demo'] ?? '').toString().isNotEmpty)
              TextButton.icon(
                onPressed: () {
                  showMessage('Demo: ${project['demo']}');
                },
                icon: const Icon(Icons.open_in_new),
                label: const Text('Live Demo'),
              ),
          ],
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    if (user == null) {
      return const Scaffold(
        body: Center(child: Text('Please login first.')),
      );
    }

    return Scaffold(
      backgroundColor: const Color(0xFFF5F5FA),
      appBar: AppBar(
        title: const Text('My Projects'),
        backgroundColor: Colors.white,
      ),
      floatingActionButton: FloatingActionButton.extended(
        onPressed: () => showProjectDialog(),
        backgroundColor: const Color(0xFF635BFF),
        foregroundColor: Colors.white,
        icon: const Icon(Icons.add),
        label: const Text('Add Project'),
      ),
      body: StreamBuilder<QuerySnapshot<Map<String, dynamic>>>(
        stream: projectsRef
            .orderBy('createdAt', descending: true)
            .snapshots(),
        builder: (context, snapshot) {
          if (snapshot.hasError) {
            return const Center(
              child: Text('Unable to load projects.'),
            );
          }

          if (snapshot.connectionState == ConnectionState.waiting) {
            return const Center(
              child: CircularProgressIndicator(),
            );
          }

          final documents = snapshot.data!.docs;

          if (documents.isEmpty) {
            return const Center(
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Icon(
                    Icons.folder_open,
                    size: 70,
                    color: Colors.grey,
                  ),
                  SizedBox(height: 16),
                  Text(
                    'No Projects Yet',
                    style: TextStyle(
                      fontSize: 22,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                  Text('Click Add Project to get started.'),
                ],
              ),
            );
          }

          return ListView.builder(
            padding: const EdgeInsets.all(20),
            itemCount: documents.length,
            itemBuilder: (context, index) {
              final document = documents[index];

              return projectCard(
                document.id,
                document.data(),
              );
            },
          );
        },
      ),
    );
  }
}
