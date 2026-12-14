
import 'package:flutter/material.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:cloud_firestore/cloud_firestore.dart';

class JobAnalysisScreen extends StatefulWidget {
  const JobAnalysisScreen({super.key});

  @override
  State<JobAnalysisScreen> createState() =>
      _JobAnalysisScreenState();
}

class _JobAnalysisScreenState extends State<JobAnalysisScreen> {
  bool loading = true;
  String errorMessage = '';

  Map<String, dynamic> resume = {};

  final Set<String> locations = {
    'India',
    'International',
    'Remote',
  };

  final Color primary = const Color(0xFF6750A4);
  final Color background = const Color(0xFFF7F7FB);

  final List<Map<String, dynamic>> jobRoles = [
    {
      'title': 'Software Developer',
      'description': 'Develop software applications and systems.',
      'skills': ['java', 'python', 'c++', 'sql', 'git', 'programming'],
      'learn': ['Data Structures', 'Algorithms', 'OOP'],
      'icon': Icons.code,
    },
    {
      'title': 'Web Developer',
      'description': 'Build and maintain modern websites.',
      'skills': ['html', 'css', 'javascript', 'react', 'node', 'git'],
      'learn': ['JavaScript', 'React', 'Responsive Design'],
      'icon': Icons.web,
    },
    {
      'title': 'Frontend Developer',
      'description': 'Create user interfaces and web experiences.',
      'skills': ['html', 'css', 'javascript', 'react', 'flutter'],
      'learn': ['React', 'UI Design', 'JavaScript'],
      'icon': Icons.design_services,
    },
    {
      'title': 'Python Developer',
      'description': 'Develop applications using Python.',
      'skills': ['python', 'sql', 'django', 'flask', 'git'],
      'learn': ['Python OOP', 'Django', 'REST API'],
      'icon': Icons.terminal,
    },
    {
      'title': 'Data Analyst',
      'description': 'Analyze data and generate useful insights.',
      'skills': ['python', 'sql', 'excel', 'power bi', 'statistics'],
      'learn': ['SQL', 'Excel', 'Power BI'],
      'icon': Icons.analytics,
    },
    {
      'title': 'Mobile App Developer',
      'description': 'Build Android, iOS and cross-platform apps.',
      'skills': ['flutter', 'dart', 'java', 'firebase', 'api'],
      'learn': ['Flutter', 'Dart', 'Firebase'],
      'icon': Icons.phone_android,
    },
    {
      'title': 'QA / Software Tester',
      'description': 'Test applications and identify software issues.',
      'skills': ['testing', 'java', 'python', 'sql', 'selenium'],
      'learn': ['Manual Testing', 'Automation Testing', 'Selenium'],
      'icon': Icons.bug_report,
    },
  ];

  @override
  void initState() {
    super.initState();
    loadResume();
  }

  Future<void> loadResume() async {
    final user = FirebaseAuth.instance.currentUser;

    if (user == null) {
      if (!mounted) return;
      setState(() {
        loading = false;
        errorMessage = 'Please login first.';
      });
      return;
    }

    setState(() {
      loading = true;
      errorMessage = '';
    });

    try {
      final doc = await FirebaseFirestore.instance
          .collection('users')
          .doc(user.uid)
          .collection('resume')
          .doc('details')
          .get();

      if (!mounted) return;

      setState(() {
        resume = doc.data() ?? {};
        loading = false;
      });
    } catch (e) {
      if (!mounted) return;

      setState(() {
        loading = false;
        errorMessage = 'Unable to load resume: $e';
      });
    }
  }

  List<String> get userSkills {
    final raw = (resume['skills'] ?? '').toString();

    return raw
        .toLowerCase()
        .split(RegExp(r'[,;\n]'))
        .map((skill) => skill.trim())
        .where((skill) => skill.isNotEmpty)
        .toList();
  }

  Map<String, dynamic> analyzeJob(
    Map<String, dynamic> job,
  ) {
    final requiredSkills = List<String>.from(job['skills']);

    final matched = requiredSkills.where((required) {
      return userSkills.any(
        (skill) =>
            skill == required ||
            skill.contains(required) ||
            required.contains(skill),
      );
    }).toList();

    final missing = requiredSkills
        .where((skill) => !matched.contains(skill))
        .toList();

    final score = requiredSkills.isEmpty
        ? 0
        : ((matched.length / requiredSkills.length) * 100).round();

    return {
      'score': score,
      'matched': matched,
      'missing': missing,
    };
  }

  Color scoreColor(int score) {
    if (score >= 60) return Colors.green;
    if (score >= 30) return Colors.orange;
    return Colors.blueGrey;
  }

  Widget sectionTitle(String title, IconData icon) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 11),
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

  Widget smallChip(
    String label, {
    Color color = Colors.blueGrey,
    Color backgroundColor = const Color(0xFFF0ECFA),
  }) {
    return Container(
      padding: const EdgeInsets.symmetric(
        horizontal: 9,
        vertical: 5,
      ),
      decoration: BoxDecoration(
        color: backgroundColor,
        borderRadius: BorderRadius.circular(20),
      ),
      child: Text(
        label,
        style: TextStyle(
          color: color,
          fontSize: 10,
          fontWeight: FontWeight.w600,
        ),
      ),
    );
  }

  Widget buildJobCard(Map<String, dynamic> job) {
    final analysis = analyzeJob(job);

    final score = analysis['score'] as int;
    final matched = analysis['matched'] as List<String>;
    final missing = analysis['missing'] as List<String>;

    final color = scoreColor(score);

    return Container(
      padding: const EdgeInsets.all(15),
      margin: const EdgeInsets.only(bottom: 12),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(13),
        border: Border.all(color: const Color(0xFFEAE8F0)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Container(
                height: 39,
                width: 39,
                decoration: BoxDecoration(
                  color: const Color(0xFFF0ECFA),
                  borderRadius: BorderRadius.circular(10),
                ),
                child: Icon(
                  job['icon'] as IconData,
                  color: primary,
                  size: 20,
                ),
              ),
              const SizedBox(width: 11),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      job['title'],
                      style: const TextStyle(
                        fontSize: 14,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                    const SizedBox(height: 3),
                    Text(
                      job['description'],
                      style: const TextStyle(
                        fontSize: 11,
                        color: Colors.black54,
                      ),
                    ),
                  ],
                ),
              ),
              Text(
                '$score%',
                style: TextStyle(
                  fontSize: 19,
                  fontWeight: FontWeight.bold,
                  color: color,
                ),
              ),
            ],
          ),
          const SizedBox(height: 13),
          ClipRRect(
            borderRadius: BorderRadius.circular(10),
            child: LinearProgressIndicator(
              value: score / 100,
              minHeight: 7,
              backgroundColor: Colors.grey.shade200,
              color: color,
            ),
          ),
          const SizedBox(height: 14),
          const Text(
            'Matching Skills',
            style: TextStyle(
              fontSize: 12,
              fontWeight: FontWeight.bold,
            ),
          ),
          const SizedBox(height: 7),
          if (matched.isEmpty)
            const Text(
              'No matching skills identified yet.',
              style: TextStyle(fontSize: 11, color: Colors.grey),
            )
          else
            Wrap(
              spacing: 6,
              runSpacing: 6,
              children: matched.map((skill) {
                return smallChip(
                  skill,
                  color: Colors.green.shade800,
                  backgroundColor: Colors.green.shade50,
                );
              }).toList(),
            ),
          const SizedBox(height: 13),
          const Text(
            'Skills to Learn',
            style: TextStyle(
              fontSize: 12,
              fontWeight: FontWeight.bold,
            ),
          ),
          const SizedBox(height: 7),
          if (missing.isEmpty)
            Text(
              'No missing skills from this checklist.',
              style: TextStyle(
                fontSize: 11,
                color: Colors.green.shade700,
              ),
            )
          else
            Wrap(
              spacing: 6,
              runSpacing: 6,
              children: missing.map((skill) {
                return smallChip(
                  skill,
                  color: Colors.orange.shade900,
                  backgroundColor: Colors.orange.shade50,
                );
              }).toList(),
            ),
          const SizedBox(height: 12),
          Text(
            'Suggested learning: ${(job['learn'] as List<String>).join(', ')}',
            style: const TextStyle(
              fontSize: 11,
              color: Colors.blueGrey,
              height: 1.5,
            ),
          ),
        ],
      ),
    );
  }

  Widget overviewCard() {
    final name = (resume['name'] ?? '').toString();
    final degree = (resume['degree'] ?? '').toString();
    final college = (resume['college'] ?? '').toString();
    final year = (resume['year'] ?? '').toString();

    return Container(
      padding: const EdgeInsets.all(15),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(13),
        border: Border.all(color: const Color(0xFFEAE8F0)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            name.isEmpty ? 'Name not added' : name,
            style: const TextStyle(
              fontSize: 17,
              fontWeight: FontWeight.bold,
            ),
          ),
          const SizedBox(height: 6),
          if (degree.isNotEmpty)
            Text(degree, style: const TextStyle(fontSize: 12)),
          if (college.isNotEmpty)
            Text(
              college,
              style: const TextStyle(
                fontSize: 11,
                color: Colors.black54,
              ),
            ),
          if (year.isNotEmpty)
            Text(
              year,
              style: const TextStyle(
                fontSize: 11,
                color: Colors.black54,
              ),
            ),
          const Divider(height: 22),
          Text(
            'Skills found: ${userSkills.length}',
            style: const TextStyle(
              fontSize: 12,
              fontWeight: FontWeight.bold,
            ),
          ),
          const SizedBox(height: 9),
          if (userSkills.isEmpty)
            const Text(
              'Add your technical skills in Resume Builder.',
              style: TextStyle(fontSize: 11, color: Colors.grey),
            )
          else
            Wrap(
              spacing: 6,
              runSpacing: 6,
              children: userSkills.map((skill) {
                return smallChip(skill, color: primary);
              }).toList(),
            ),
        ],
      ),
    );
  }

  Widget locationFilters() {
    return Wrap(
      spacing: 8,
      runSpacing: 7,
      children: [
        'India',
        'International',
        'Remote',
      ].map((location) {
        final selected = locations.contains(location);

        return FilterChip(
          label: Text(
            location,
            style: const TextStyle(fontSize: 11),
          ),
          selected: selected,
          showCheckmark: true,
          selectedColor: const Color(0xFFEAE4FA),
          onSelected: (value) {
            setState(() {
              if (value) {
                locations.add(location);
              } else {
                locations.remove(location);
              }
            });
          },
        );
      }).toList(),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: background,
      appBar: AppBar(
        title: const Text(
          'AI Career & Job Analysis',
          style: TextStyle(
            fontSize: 17,
            fontWeight: FontWeight.bold,
          ),
        ),
        backgroundColor: Colors.white,
        surfaceTintColor: Colors.white,
        elevation: 0,
        actions: [
          IconButton(
            onPressed: loading ? null : loadResume,
            icon: const Icon(Icons.refresh),
            tooltip: 'Refresh Resume',
          ),
        ],
      ),
      body: loading
          ? const Center(child: CircularProgressIndicator())
          : errorMessage.isNotEmpty
              ? Center(
                  child: Padding(
                    padding: const EdgeInsets.all(20),
                    child: Text(
                      errorMessage,
                      textAlign: TextAlign.center,
                    ),
                  ),
                )
              : Center(
                  child: ConstrainedBox(
                    constraints: const BoxConstraints(maxWidth: 850),
                    child: SingleChildScrollView(
                      padding: const EdgeInsets.all(18),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          const Text(
                            'Find Your Career Opportunities',
                            style: TextStyle(
                              fontSize: 20,
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                          const SizedBox(height: 5),
                          const Text(
                            'Explore career paths based on your resume skills.',
                            style: TextStyle(
                              fontSize: 12,
                              color: Colors.black54,
                            ),
                          ),
                          const SizedBox(height: 20),

                          sectionTitle(
                            'Your Resume Overview',
                            Icons.description_outlined,
                          ),
                          overviewCard(),

                          const SizedBox(height: 20),
                          sectionTitle(
                            'Job Locations',
                            Icons.public,
                          ),
                          const Text(
                            'Select your preferred locations.',
                            style: TextStyle(
                              fontSize: 11,
                              color: Colors.black54,
                            ),
                          ),
                          const SizedBox(height: 8),
                          locationFilters(),

                          const SizedBox(height: 22),
                          sectionTitle(
                            'Recommended Job Roles',
                            Icons.work_outline,
                          ),
                          const Text(
                            'Estimated skill overlap based on your resume. '
                            'These are career suggestions, not live vacancies.',
                            style: TextStyle(
                              fontSize: 11,
                              color: Colors.black54,
                            ),
                          ),
                          const SizedBox(height: 13),

                          if (userSkills.isEmpty)
                            Container(
                              width: double.infinity,
                              padding: const EdgeInsets.all(13),
                              margin: const EdgeInsets.only(bottom: 13),
                              decoration: BoxDecoration(
                                color: const Color(0xFFFFF5E5),
                                borderRadius: BorderRadius.circular(11),
                              ),
                              child: const Text(
                                'Add skills in Resume Builder and save your resume to get more useful suggestions.',
                                style: TextStyle(fontSize: 12),
                              ),
                            ),

                          ...jobRoles.map(buildJobCard),

                          Container(
                            padding: const EdgeInsets.all(14),
                            decoration: BoxDecoration(
                              color: const Color(0xFFF0ECFA),
                              borderRadius: BorderRadius.circular(11),
                            ),
                            child: const Text(
                              'Note: Match percentages are simple skill-overlap estimates, not AI predictions or guarantees of employment. Location filters are preferences only; they do not filter live vacancies.',
                              style: TextStyle(
                                fontSize: 11,
                                color: Colors.black54,
                                height: 1.5,
                              ),
                            ),
                          ),
                          const SizedBox(height: 20),
                        ],
                      ),
                    ),
                  ),
                ),
    );
  }
}
