
import 'package:flutter/material.dart';

class LearningRoadmapScreen extends StatefulWidget {
  const LearningRoadmapScreen({super.key});

  @override
  State<LearningRoadmapScreen> createState() =>
      _LearningRoadmapScreenState();
}

class _LearningRoadmapScreenState
    extends State<LearningRoadmapScreen> {
  static const Color primary = Color(0xFF6C63C7);
  static const Color background = Color(0xFFF7F7FB);

  String selectedRole = 'Flutter Developer';

  final Map<String, List<Map<String, String>>> roadmaps = {
    'Flutter Developer': [
      {
        'title': 'Dart Programming',
        'duration': 'Week 1–2',
        'description': 'Learn variables, data types, functions, OOP and collections.',
        'project': 'Build a Dart calculator.',
      },
      {
        'title': 'Flutter Fundamentals',
        'duration': 'Week 3–4',
        'description': 'Learn widgets, layouts, navigation and stateful widgets.',
        'project': 'Build a personal profile app.',
      },
      {
        'title': 'Firebase Integration',
        'duration': 'Week 5–6',
        'description': 'Learn Firebase Authentication and Cloud Firestore basics.',
        'project': 'Build a login and registration app.',
      },
      {
        'title': 'API Integration',
        'duration': 'Week 7',
        'description': 'Learn HTTP requests, JSON parsing and error handling.',
        'project': 'Build a weather information app.',
      },
      {
        'title': 'Final Project',
        'duration': 'Week 8',
        'description': 'Combine your knowledge into a complete Flutter application.',
        'project': 'Build and test a complete app.',
      },
    ],
    'Web Developer': [
      {
        'title': 'HTML Fundamentals',
        'duration': 'Week 1',
        'description': 'Learn HTML elements, forms, tables and semantic tags.',
        'project': 'Create a personal profile webpage.',
      },
      {
        'title': 'CSS Fundamentals',
        'duration': 'Week 2',
        'description': 'Learn colors, layouts, Flexbox, Grid and responsive design.',
        'project': 'Design a responsive landing page.',
      },
      {
        'title': 'JavaScript',
        'duration': 'Week 3–4',
        'description': 'Learn variables, functions, arrays, objects and DOM.',
        'project': 'Build an interactive calculator.',
      },
      {
        'title': 'React',
        'duration': 'Week 5–6',
        'description': 'Learn components, props, state and hooks.',
        'project': 'Build a task management interface.',
      },
      {
        'title': 'Backend and Database',
        'duration': 'Week 7–8',
        'description': 'Understand APIs, authentication and database basics.',
        'project': 'Build a simple full-stack application.',
      },
    ],
    'Python Developer': [
      {
        'title': 'Python Basics',
        'duration': 'Week 1–2',
        'description': 'Learn variables, conditions, loops and functions.',
        'project': 'Build a number guessing application.',
      },
      {
        'title': 'Python OOP',
        'duration': 'Week 3',
        'description': 'Learn classes, objects, inheritance and exceptions.',
        'project': 'Build a student management program.',
      },
      {
        'title': 'Database and SQL',
        'duration': 'Week 4',
        'description': 'Learn SQL queries and database connections.',
        'project': 'Build a simple database application.',
      },
      {
        'title': 'Python Web Development',
        'duration': 'Week 5–6',
        'description': 'Understand Flask, routes and REST APIs.',
        'project': 'Build a basic web application.',
      },
      {
        'title': 'Final Project',
        'duration': 'Week 7–8',
        'description': 'Combine Python, database and API concepts.',
        'project': 'Build a complete Python project.',
      },
    ],
  };

  final Set<String> completedSteps = {};

  List<Map<String, String>> get currentRoadmap =>
      roadmaps[selectedRole]!;

  int get completedCount => currentRoadmap
      .where((step) => completedSteps.contains(step['title']))
      .length;

  @override
  Widget build(BuildContext context) {
    final progress = completedCount / currentRoadmap.length;

    return Scaffold(
      backgroundColor: background,
      appBar: AppBar(
        backgroundColor: Colors.white,
        surfaceTintColor: Colors.white,
        elevation: 0,
        title: const Text(
          'Learning Roadmap',
          style: TextStyle(
            fontSize: 18,
            fontWeight: FontWeight.w700,
            color: Color(0xFF25243A),
          ),
        ),
      ),
      body: Center(
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 1050),
          child: SingleChildScrollView(
            padding: const EdgeInsets.symmetric(
              horizontal: 16,
              vertical: 18,
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Text(
                  'Your Career Learning Path',
                  style: TextStyle(
                    fontSize: 21,
                    fontWeight: FontWeight.w700,
                    color: Color(0xFF25243A),
                  ),
                ),
                const SizedBox(height: 5),
                const Text(
                  'Learn step by step and track your progress.',
                  style: TextStyle(
                    fontSize: 12,
                    color: Colors.black54,
                  ),
                ),
                const SizedBox(height: 18),

                // Role selector
                Container(
                  padding: const EdgeInsets.all(13),
                  decoration: BoxDecoration(
                    color: Colors.white,
                    borderRadius: BorderRadius.circular(12),
                    border: Border.all(color: const Color(0xFFEAE9F1)),
                  ),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      const Text(
                        'SELECT CAREER ROLE',
                        style: TextStyle(
                          fontSize: 10,
                          fontWeight: FontWeight.w700,
                          letterSpacing: 0.7,
                          color: Colors.black54,
                        ),
                      ),
                      const SizedBox(height: 7),
                      DropdownButtonFormField<String>(
                        initialValue: selectedRole,
                        isExpanded: true,
                        decoration: InputDecoration(
                          prefixIcon: const Icon(
                            Icons.work_outline,
                            size: 19,
                          ),
                          contentPadding: const EdgeInsets.symmetric(
                            horizontal: 12,
                            vertical: 10,
                          ),
                          border: OutlineInputBorder(
                            borderRadius: BorderRadius.circular(9),
                          ),
                        ),
                        style: const TextStyle(
                          fontSize: 13,
                          color: Color(0xFF25243A),
                        ),
                        items: roadmaps.keys.map((role) {
                          return DropdownMenuItem(
                            value: role,
                            child: Text(role),
                          );
                        }).toList(),
                        onChanged: (value) {
                          if (value != null) {
                            setState(() => selectedRole = value);
                          }
                        },
                      ),
                    ],
                  ),
                ),

                const SizedBox(height: 14),

                // Progress card
                Container(
                  width: double.infinity,
                  padding: const EdgeInsets.all(16),
                  decoration: BoxDecoration(
                    color: const Color(0xFFF0EEFF),
                    borderRadius: BorderRadius.circular(13),
                    border: Border.all(
                      color: const Color(0xFFE4E0FF),
                    ),
                  ),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          const Text(
                            'Overall Progress',
                            style: TextStyle(
                              fontSize: 14,
                              fontWeight: FontWeight.w700,
                              color: Color(0xFF302C59),
                            ),
                          ),
                          Text(
                            '${(progress * 100).round()}%',
                            style: const TextStyle(
                              fontSize: 17,
                              fontWeight: FontWeight.w800,
                              color: primary,
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 11),
                      ClipRRect(
                        borderRadius: BorderRadius.circular(10),
                        child: LinearProgressIndicator(
                          value: progress,
                          minHeight: 7,
                          backgroundColor: Colors.white,
                          color: primary,
                        ),
                      ),
                      const SizedBox(height: 9),
                      Text(
                        '$completedCount of ${currentRoadmap.length} learning steps completed',
                        style: const TextStyle(
                          fontSize: 11,
                          color: Color(0xFF55516F),
                        ),
                      ),
                    ],
                  ),
                ),

                const SizedBox(height: 22),

                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    const Text(
                      'Learning Steps',
                      style: TextStyle(
                        fontSize: 16,
                        fontWeight: FontWeight.w700,
                        color: Color(0xFF25243A),
                      ),
                    ),
                    Text(
                      '${currentRoadmap.length} steps',
                      style: const TextStyle(
                        fontSize: 11,
                        color: Colors.black54,
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 12),

                ...currentRoadmap.asMap().entries.map((entry) {
                  final index = entry.key;
                  final step = entry.value;
                  final title = step['title']!;
                  final isCompleted =
                      completedSteps.contains(title);

                  return Container(
                    margin: const EdgeInsets.only(bottom: 11),
                    padding: const EdgeInsets.all(14),
                    decoration: BoxDecoration(
                      color: Colors.white,
                      borderRadius: BorderRadius.circular(12),
                      border: Border.all(
                        color: isCompleted
                            ? const Color(0xFFCDE8D8)
                            : const Color(0xFFEAE9F1),
                      ),
                    ),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Row(
                          children: [
                            Container(
                              width: 34,
                              height: 34,
                              decoration: BoxDecoration(
                                color: isCompleted
                                    ? const Color(0xFFE5F5EB)
                                    : const Color(0xFFF0EEFF),
                                borderRadius: BorderRadius.circular(9),
                              ),
                              child: Icon(
                                isCompleted
                                    ? Icons.check_circle_outline
                                    : Icons.school_outlined,
                                size: 19,
                                color: isCompleted
                                    ? Colors.green
                                    : primary,
                              ),
                            ),
                            const SizedBox(width: 10),
                            Expanded(
                              child: Column(
                                crossAxisAlignment:
                                    CrossAxisAlignment.start,
                                children: [
                                  Text(
                                    'STEP ${index + 1}',
                                    style: const TextStyle(
                                      fontSize: 9,
                                      letterSpacing: 0.6,
                                      color: Colors.black45,
                                      fontWeight: FontWeight.w700,
                                    ),
                                  ),
                                  const SizedBox(height: 2),
                                  Text(
                                    title,
                                    style: const TextStyle(
                                      fontSize: 14,
                                      fontWeight: FontWeight.w700,
                                      color: Color(0xFF25243A),
                                    ),
                                  ),
                                ],
                              ),
                            ),
                            if (isCompleted)
                              Container(
                                padding: const EdgeInsets.symmetric(
                                  horizontal: 8,
                                  vertical: 5,
                                ),
                                decoration: BoxDecoration(
                                  color: const Color(0xFFE5F5EB),
                                  borderRadius: BorderRadius.circular(20),
                                ),
                                child: const Text(
                                  'Completed',
                                  style: TextStyle(
                                    fontSize: 9,
                                    color: Color(0xFF23834A),
                                    fontWeight: FontWeight.w700,
                                  ),
                                ),
                              ),
                          ],
                        ),

                        const SizedBox(height: 11),

                        Row(
                          children: [
                            const Icon(
                              Icons.schedule_outlined,
                              size: 14,
                              color: primary,
                            ),
                            const SizedBox(width: 5),
                            Text(
                              step['duration']!,
                              style: const TextStyle(
                                fontSize: 11,
                                color: primary,
                                fontWeight: FontWeight.w600,
                              ),
                            ),
                          ],
                        ),

                        const SizedBox(height: 7),

                        Text(
                          step['description']!,
                          style: const TextStyle(
                            fontSize: 12,
                            height: 1.4,
                            color: Color(0xFF656477),
                          ),
                        ),

                        const SizedBox(height: 10),

                        Container(
                          width: double.infinity,
                          padding: const EdgeInsets.all(10),
                          decoration: BoxDecoration(
                            color: const Color(0xFFF7F7FB),
                            borderRadius: BorderRadius.circular(8),
                          ),
                          child: Row(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              const Icon(
                                Icons.lightbulb_outline,
                                size: 16,
                                color: primary,
                              ),
                              const SizedBox(width: 7),
                              Expanded(
                                child: Text(
                                  'Practice: ${step['project']}',
                                  style: const TextStyle(
                                    fontSize: 11,
                                    height: 1.35,
                                    color: Color(0xFF48465B),
                                    fontWeight: FontWeight.w500,
                                  ),
                                ),
                              ),
                            ],
                          ),
                        ),

                        const SizedBox(height: 7),

                        InkWell(
                          borderRadius: BorderRadius.circular(8),
                          onTap: () {
                            setState(() {
                              if (isCompleted) {
                                completedSteps.remove(title);
                              } else {
                                completedSteps.add(title);
                              }
                            });
                          },
                          child: Padding(
                            padding: const EdgeInsets.symmetric(
                              vertical: 5,
                              horizontal: 2,
                            ),
                            child: Row(
                              children: [
                                SizedBox(
                                  width: 20,
                                  height: 20,
                                  child: Checkbox(
                                    value: isCompleted,
                                    activeColor: Colors.green,
                                    onChanged: (value) {
                                      setState(() {
                                        if (value == true) {
                                          completedSteps.add(title);
                                        } else {
                                          completedSteps.remove(title);
                                        }
                                      });
                                    },
                                  ),
                                ),
                                const SizedBox(width: 8),
                                Text(
                                  isCompleted
                                      ? 'Mark as incomplete'
                                      : 'Mark as completed',
                                  style: TextStyle(
                                    fontSize: 11,
                                    fontWeight: FontWeight.w600,
                                    color: isCompleted
                                        ? Colors.green
                                        : const Color(0xFF55516F),
                                  ),
                                ),
                              ],
                            ),
                          ),
                        ),
                      ],
                    ),
                  );
                }),

                const SizedBox(height: 5),
                const Text(
                  'Note: This is a sample learning roadmap. Durations are estimates, not guaranteed job-preparation timelines. Progress is stored locally and resets when this screen is recreated.',
                  style: TextStyle(
                    fontSize: 10,
                    height: 1.4,
                    color: Colors.black45,
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
