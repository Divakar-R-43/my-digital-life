
import 'package:flutter/material.dart';
import 'package:cloud_firestore/cloud_firestore.dart';

class PortfolioViewScreen extends StatelessWidget {
  final String userId;

  const PortfolioViewScreen({
    super.key,
    required this.userId,
  });

  List<String> _readSkills(dynamic value) {
    if (value is List) {
      return value.map((e) => e.toString()).toList();
    }

    if (value is String && value.trim().isNotEmpty) {
      return value.split(',').map((e) => e.trim()).toList();
    }

    return [];
  }

  List<Map<String, dynamic>> _readProjects(dynamic value) {
    if (value is List) {
      return value
          .where((e) => e is Map)
          .map((e) => Map<String, dynamic>.from(e as Map))
          .toList();
    }

    return [];
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Professional Portfolio'),
        centerTitle: true,
      ),
      body: FutureBuilder<DocumentSnapshot<Map<String, dynamic>>>(
        future: FirebaseFirestore.instance
            .collection('public_portfolios')
            .doc(userId)
            .get(),
        builder: (context, snapshot) {
          if (snapshot.connectionState == ConnectionState.waiting) {
            return const Center(child: CircularProgressIndicator());
          }

          if (snapshot.hasError) {
            return const Center(
              child: Text('Unable to load portfolio.'),
            );
          }

          if (!snapshot.hasData || !snapshot.data!.exists) {
            return const Center(
              child: Text('Portfolio not found.'),
            );
          }

          final data = snapshot.data!.data() ?? {};

          if (data['isPublished'] != true) {
            return const Center(
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Icon(Icons.lock_outline, size: 55),
                  SizedBox(height: 12),
                  Text(
                    'This portfolio is currently private.',
                    style: TextStyle(fontSize: 18),
                  ),
                ],
              ),
            );
          }

          final name = data['name']?.toString() ?? 'Portfolio';
          final headline = data['headline']?.toString() ?? '';
          final about = data['about']?.toString() ?? '';
          final college = data['college']?.toString() ?? '';
          final degree = data['degree']?.toString() ?? '';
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
                    const Center(
                      child: CircleAvatar(
                        radius: 48,
                        child: Icon(Icons.person, size: 55),
                      ),
                    ),
                    const SizedBox(height: 18),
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
                          style: const TextStyle(fontSize: 17),
                        ),
                      ),
                    ],
                    const SizedBox(height: 30),
                    _heading('About Me'),
                    Text(
                      about.isEmpty ? 'Not added.' : about,
                    ),
                    const SizedBox(height: 25),
                    _heading('Education'),
                    Text(college),
                    Text(degree),
                    const SizedBox(height: 25),
                    _heading('Skills'),
                    if (skills.isEmpty)
                      const Text('No skills added.'),
                    Wrap(
                      spacing: 8,
                      runSpacing: 8,
                      children: skills
                          .map((skill) => Chip(label: Text(skill)))
                          .toList(),
                    ),
                    const SizedBox(height: 25),
                    _heading('Projects'),
                    if (projects.isEmpty)
                      const Text('No projects added.'),
                    ...projects.map(
                      (project) => Card(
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

  Widget _heading(String title) {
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
