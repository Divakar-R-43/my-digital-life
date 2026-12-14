
import 'package:flutter/material.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:cloud_firestore/cloud_firestore.dart';

class AdminDashboardScreen extends StatelessWidget {
  const AdminDashboardScreen({super.key});

  Future<Map<String, int>> _loadStatistics(String uid) async {
    final firestore = FirebaseFirestore.instance;

    final collections = {
      'Projects': 'projects',
      'Skills': 'skills',
      'Job Applications': 'applications',
      'Saved Jobs': 'saved_jobs',
      'Certificates': 'certificates',
      'Tasks': 'tasks',
      'Notes': 'notes',
    };

    final Map<String, int> statistics = {};

    for (final entry in collections.entries) {
      try {
        final snapshot = await firestore
            .collection('users')
            .doc(uid)
            .collection(entry.value)
            .get();

        statistics[entry.key] = snapshot.docs.length;
      } catch (e) {
        statistics[entry.key] = -1;
      }
    }

    return statistics;
  }

  @override
  Widget build(BuildContext context) {
    final user = FirebaseAuth.instance.currentUser;

    if (user == null) {
      return const Scaffold(
        body: Center(
          child: Text('Please login first'),
        ),
      );
    }

    return Scaffold(
      appBar: AppBar(
        title: const Text(
          'Admin Dashboard',
          style: TextStyle(fontWeight: FontWeight.bold),
        ),
        backgroundColor: Colors.white,
      ),
      body: FutureBuilder<Map<String, int>>(
        future: _loadStatistics(user.uid),
        builder: (context, snapshot) {
          if (snapshot.connectionState == ConnectionState.waiting) {
            return const Center(
              child: CircularProgressIndicator(),
            );
          }

          if (snapshot.hasError || !snapshot.hasData) {
            return const Center(
              child: Text('Unable to load dashboard statistics'),
            );
          }

          final stats = snapshot.data!;

          final total = stats.values
              .where((value) => value >= 0)
              .fold<int>(0, (sum, value) => sum + value);

          return RefreshIndicator(
            onRefresh: () async {
              (context as Element).markNeedsBuild();
              await Future.delayed(
                const Duration(milliseconds: 300),
              );
            },
            child: SingleChildScrollView(
              physics: const AlwaysScrollableScrollPhysics(),
              padding: const EdgeInsets.all(18),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Container(
                    width: double.infinity,
                    padding: const EdgeInsets.all(22),
                    decoration: BoxDecoration(
                      gradient: const LinearGradient(
                        colors: [
                          Color(0xFF6750A4),
                          Color(0xFF9277D8),
                        ],
                      ),
                      borderRadius: BorderRadius.circular(18),
                    ),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        const Icon(
                          Icons.admin_panel_settings,
                          color: Colors.white,
                          size: 35,
                        ),
                        const SizedBox(height: 12),
                        const Text(
                          'Welcome to Admin Dashboard',
                          style: TextStyle(
                            color: Colors.white,
                            fontSize: 21,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                        const SizedBox(height: 8),
                        Text(
                          user.email ?? 'Logged-in account',
                          style: const TextStyle(
                            color: Colors.white70,
                          ),
                        ),
                        const SizedBox(height: 15),
                        Text(
                          'Total records: $total',
                          style: const TextStyle(
                            color: Colors.white,
                            fontSize: 17,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(height: 25),
                  const Text(
                    'Platform Statistics',
                    style: TextStyle(
                      fontSize: 21,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                  const SizedBox(height: 15),
                  GridView.count(
                    crossAxisCount: 2,
                    shrinkWrap: true,
                    physics: const NeverScrollableScrollPhysics(),
                    crossAxisSpacing: 12,
                    mainAxisSpacing: 12,
                    childAspectRatio: 1.25,
                    children: [
                      _statCard(
                        'Projects',
                        stats['Projects'] ?? 0,
                        Icons.work_outline,
                        Colors.orange,
                      ),
                      _statCard(
                        'Skills',
                        stats['Skills'] ?? 0,
                        Icons.code,
                        Colors.green,
                      ),
                      _statCard(
                        'Job Applications',
                        stats['Job Applications'] ?? 0,
                        Icons.track_changes,
                        Colors.blue,
                      ),
                      _statCard(
                        'Saved Jobs',
                        stats['Saved Jobs'] ?? 0,
                        Icons.bookmark_outline,
                        Colors.purple,
                      ),
                      _statCard(
                        'Certificates',
                        stats['Certificates'] ?? 0,
                        Icons.workspace_premium_outlined,
                        Colors.amber,
                      ),
                      _statCard(
                        'Tasks',
                        stats['Tasks'] ?? 0,
                        Icons.task_alt,
                        Colors.teal,
                      ),
                      _statCard(
                        'Notes',
                        stats['Notes'] ?? 0,
                        Icons.note_alt_outlined,
                        Colors.brown,
                      ),
                    ],
                  ),
                  const SizedBox(height: 25),
                  const Text(
                    'Account Information',
                    style: TextStyle(
                      fontSize: 20,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                  const SizedBox(height: 12),
                  Card(
                    color: Colors.white,
                    child: ListTile(
                      leading: const CircleAvatar(
                        child: Icon(Icons.person),
                      ),
                      title: const Text('Logged-in account'),
                      subtitle: Text(user.email ?? 'Email unavailable'),
                    ),
                  ),
                  const SizedBox(height: 12),
                  const Text(
                    'Note: These statistics show records belonging '
                    'to the currently logged-in account only. '
                    'They are not platform-wide user analytics.',
                    style: TextStyle(
                      color: Colors.black54,
                      fontSize: 13,
                    ),
                  ),
                ],
              ),
            ),
          );
        },
      ),
    );
  }

  Widget _statCard(
    String title,
    int count,
    IconData icon,
    Color color,
  ) {
    return Container(
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(
          color: Colors.black.withValues(alpha: 0.06),
        ),
      ),
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Icon(icon, color: color, size: 29),
          const SizedBox(height: 9),
          Text(
            count < 0 ? 'N/A' : count.toString(),
            style: const TextStyle(
              fontSize: 23,
              fontWeight: FontWeight.bold,
            ),
          ),
          const SizedBox(height: 5),
          Text(
            title,
            textAlign: TextAlign.center,
            style: const TextStyle(
              fontSize: 12,
              color: Colors.black54,
            ),
          ),
        ],
      ),
    );
  }
}
