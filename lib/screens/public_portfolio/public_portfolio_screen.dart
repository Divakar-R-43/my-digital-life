
import 'package:flutter/material.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';

class PublicPortfolioScreen extends StatelessWidget {
  const PublicPortfolioScreen({super.key});

  List<String> _readSkills(dynamic value) {
    if (value is List) {
      return value.map((item) => item.toString()).toList();
    }

    if (value is String && value.trim().isNotEmpty) {
      return value.split(',').map((item) => item.trim()).toList();
    }

    return [];
  }

  List<Map<String, dynamic>> _readProjects(dynamic value) {
    if (value is List) {
      return value
          .where((item) => item is Map)
          .map((item) => Map<String, dynamic>.from(item as Map))
          .toList();
    }

    return [];
  }

  Future<void> _togglePublish(
    BuildContext context,
    String userId,
    bool currentlyPublished,
  ) async {
    try {
      await FirebaseFirestore.instance
          .collection('public_portfolios')
          .doc(userId)
          .update({
        'isPublished': !currentlyPublished,
        'updatedAt': FieldValue.serverTimestamp(),
      });

      if (!context.mounted) return;

      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(
            currentlyPublished
                ? 'Portfolio unpublished successfully.'
                : 'Portfolio published successfully.',
          ),
        ),
      );
    } catch (e) {
      if (!context.mounted) return;

      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Error: $e')),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    final user = FirebaseAuth.instance.currentUser;

    if (user == null) {
      return Scaffold(
        appBar: AppBar(title: const Text('Public Portfolio')),
        body: const Center(
          child: Text('Please login first.'),
        ),
      );
    }

    return Scaffold(
      appBar: AppBar(
        title: const Text('Public Portfolio'),
        centerTitle: true,
      ),
      body: StreamBuilder<DocumentSnapshot<Map<String, dynamic>>>(
        stream: FirebaseFirestore.instance
            .collection('public_portfolios')
            .doc(user.uid)
            .snapshots(),
        builder: (context, snapshot) {
          if (snapshot.connectionState == ConnectionState.waiting) {
            return const Center(child: CircularProgressIndicator());
          }

          if (snapshot.hasError) {
            return Center(
              child: Padding(
                padding: const EdgeInsets.all(20),
                child: Text(
                  'Firestore Error:\n${snapshot.error}',
                  textAlign: TextAlign.center,
                  style: const TextStyle(color: Colors.red),
                ),
              ),
            );
          }

          if (!snapshot.hasData || !snapshot.data!.exists) {
            return const Center(
              child: Text('Portfolio document not found.'),
            );
          }

          final data = snapshot.data!.data() ?? {};

          final name = data['name']?.toString() ?? 'Your Name';
          final headline = data['headline']?.toString() ?? '';
          final about = data['about']?.toString() ?? '';
          final college = data['college']?.toString() ?? '';
          final degree = data['degree']?.toString() ?? '';
          final isPublished = data['isPublished'] == true;

          final skills = _readSkills(data['skills']);
          final projects = _readProjects(data['projects']);

          return SingleChildScrollView(
            padding: const EdgeInsets.all(24),
            child: Center(
              child: ConstrainedBox(
                constraints: const BoxConstraints(maxWidth: 850),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Center(
                      child: CircleAvatar(
                        radius: 48,
                        backgroundColor: Colors.deepPurple.shade100,
                        child: const Icon(
                          Icons.person,
                          size: 55,
                          color: Colors.deepPurple,
                        ),
                      ),
                    ),
                    const SizedBox(height: 20),
                    Center(
                      child: Text(
                        name,
                        textAlign: TextAlign.center,
                        style: const TextStyle(
                          fontSize: 30,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                    ),
                    if (headline.isNotEmpty) ...[
                      const SizedBox(height: 8),
                      Center(
                        child: Text(
                          headline,
                          textAlign: TextAlign.center,
                          style: TextStyle(
                            fontSize: 17,
                            color: Colors.grey.shade700,
                          ),
                        ),
                      ),
                    ],
                    const SizedBox(height: 20),

                    // Publish status
                    Center(
                      child: Chip(
                        avatar: Icon(
                          isPublished ? Icons.public : Icons.lock_outline,
                          color: isPublished ? Colors.green : Colors.orange,
                        ),
                        label: Text(
                          isPublished ? 'Published' : 'Private',
                        ),
                      ),
                    ),
                    const SizedBox(height: 12),

                    // Publish / Unpublish button
                    Center(
                      child: FilledButton.icon(
                        onPressed: () => _togglePublish(
                          context,
                          user.uid,
                          isPublished,
                        ),
                        icon: Icon(
                          isPublished ? Icons.visibility_off : Icons.publish,
                        ),
                        label: Text(
                          isPublished
                              ? 'Unpublish Portfolio'
                              : 'Publish Portfolio',
                        ),
                      ),
                    ),

                    const SizedBox(height: 32),
                    _sectionTitle('About Me'),
                    Text(
                      about.isEmpty
                          ? 'About information not added.'
                          : about,
                    ),
                    const SizedBox(height: 25),

                    _sectionTitle('Education'),
                    Text(college),
                    Text(degree),
                    const SizedBox(height: 25),

                    _sectionTitle('Skills'),
                    if (skills.isEmpty)
                      const Text('No skills added yet.'),
                    Wrap(
                      spacing: 8,
                      runSpacing: 8,
                      children: skills
                          .map((skill) => Chip(label: Text(skill)))
                          .toList(),
                    ),
                    const SizedBox(height: 25),

                    _sectionTitle('Projects'),
                    if (projects.isEmpty)
                      const Text('No projects added yet.'),
                    ...projects.map(
                      (project) => Card(
                        margin: const EdgeInsets.only(bottom: 12),
                        child: ListTile(
                          leading: const Icon(Icons.code),
                          title: Text(
                            project['name']?.toString() ?? 'Project',
                          ),
                          subtitle: Text(
                            project['description']?.toString() ?? '',
                          ),
                        ),
                      ),
                    ),

                    const SizedBox(height: 30),
                    const Center(
                      child: Text(
                        'Built with My Digital Life',
                        style: TextStyle(color: Colors.grey),
                      ),
                    ),
                  ],
                ),
              ),
            ),
          );
        },
      ),
    );
  }

  Widget _sectionTitle(String title) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 12),
      child: Text(
        title,
        style: const TextStyle(
          fontSize: 21,
          fontWeight: FontWeight.bold,
        ),
      ),
    );
  }
}
