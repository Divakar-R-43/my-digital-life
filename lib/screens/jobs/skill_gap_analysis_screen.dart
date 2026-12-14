
import 'package:flutter/material.dart';

class SkillGapAnalysisScreen extends StatefulWidget {
  const SkillGapAnalysisScreen({super.key});

  @override
  State<SkillGapAnalysisScreen> createState() =>
      _SkillGapAnalysisScreenState();
}

class _SkillGapAnalysisScreenState
    extends State<SkillGapAnalysisScreen> {
  static const Color primary = Color(0xFF6750A4);
  static const Color background = Color(0xFFF7F7FB);

  final List<String> availableSkills = [
    'Dart', 'Flutter', 'Python', 'Java',
    'HTML', 'CSS', 'JavaScript', 'React',
    'Firebase', 'SQL', 'Git', 'REST API',
  ];

  final Set<String> selectedSkills = {
    'Python', 'HTML', 'CSS',
  };

  final Map<String, List<String>> jobSkills = {
    'Flutter Developer': [
      'Dart', 'Flutter', 'Firebase',
      'REST API', 'Git', 'SQL',
    ],
    'Web Developer': [
      'HTML', 'CSS', 'JavaScript',
      'React', 'REST API', 'Git',
    ],
    'Python Developer': [
      'Python', 'SQL', 'REST API',
      'Git', 'JavaScript',
    ],
  };

  String selectedRole = 'Flutter Developer';

  List<String> get requiredSkills => jobSkills[selectedRole]!;

  List<String> get matchedSkills =>
      requiredSkills.where((skill) => selectedSkills.contains(skill)).toList();

  List<String> get missingSkills =>
      requiredSkills.where((skill) => !selectedSkills.contains(skill)).toList();

  double get matchPercentage =>
      requiredSkills.isEmpty ? 0 : matchedSkills.length / requiredSkills.length;

  Color get progressColor {
    if (matchPercentage >= 0.75) return Colors.green;
    if (matchPercentage >= 0.40) return Colors.orange;
    return Colors.red;
  }

  void toggleSkill(String skill, bool selected) {
    setState(() {
      if (selected) {
        selectedSkills.add(skill);
      } else {
        selectedSkills.remove(skill);
      }
    });
  }

  Widget sectionCard({
    required String title,
    required Widget child,
    String? subtitle,
    IconData? icon,
  }) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(15),
      margin: const EdgeInsets.only(bottom: 13),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: const Color(0xFFEAE8F0)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              if (icon != null) ...[
                Icon(icon, color: primary, size: 18),
                const SizedBox(width: 8),
              ],
              Expanded(
                child: Text(
                  title,
                  style: const TextStyle(
                    fontSize: 14,
                    fontWeight: FontWeight.bold,
                  ),
                ),
              ),
            ],
          ),
          if (subtitle != null) ...[
            const SizedBox(height: 5),
            Text(
              subtitle,
              style: const TextStyle(
                fontSize: 10,
                color: Colors.black54,
              ),
            ),
          ],
          const SizedBox(height: 13),
          child,
        ],
      ),
    );
  }

  Widget buildRoleSelector() {
    return sectionCard(
      title: 'Select Target Job Role',
      subtitle: 'Choose the role you want to prepare for.',
      icon: Icons.work_outline,
      child: DropdownButtonFormField<String>(
        initialValue: selectedRole,
        isExpanded: true,
        decoration: InputDecoration(
          labelText: 'Job Role',
          labelStyle: const TextStyle(fontSize: 12),
          contentPadding: const EdgeInsets.symmetric(
            horizontal: 12,
            vertical: 11,
          ),
          border: OutlineInputBorder(
            borderRadius: BorderRadius.circular(9),
          ),
        ),
        items: jobSkills.keys.map((role) {
          return DropdownMenuItem(
            value: role,
            child: Text(
              role,
              style: const TextStyle(fontSize: 12),
            ),
          );
        }).toList(),
        onChanged: (value) {
          if (value != null) {
            setState(() {
              selectedRole = value;
            });
          }
        },
      ),
    );
  }

  Widget buildSkillSelector() {
    return sectionCard(
      title: 'Your Current Skills',
      subtitle: 'Select the skills you already know.',
      icon: Icons.psychology_outlined,
      child: Wrap(
        spacing: 7,
        runSpacing: 7,
        children: availableSkills.map((skill) {
          final isSelected = selectedSkills.contains(skill);

          return FilterChip(
            label: Text(
              skill,
              style: const TextStyle(fontSize: 10),
            ),
            selected: isSelected,
            showCheckmark: true,
            visualDensity: VisualDensity.compact,
            padding: const EdgeInsets.symmetric(horizontal: 3),
            onSelected: (value) => toggleSkill(skill, value),
            selectedColor: const Color(0xFFECE6F8),
            checkmarkColor: primary,
            side: BorderSide(
              color: isSelected
                  ? primary.withValues(alpha: 0.4)
                  : const Color(0xFFE5E3EA),
            ),
          );
        }).toList(),
      ),
    );
  }

  Widget buildCountCard(String title, int count, Color color) {
    return Container(
      padding: const EdgeInsets.symmetric(vertical: 13),
      decoration: BoxDecoration(
        color: color.withValues(alpha: 0.07),
        borderRadius: BorderRadius.circular(10),
      ),
      child: Column(
        children: [
          Text(
            '$count',
            style: TextStyle(
              fontSize: 23,
              fontWeight: FontWeight.bold,
              color: color,
            ),
          ),
          const SizedBox(height: 3),
          Text(
            title,
            style: const TextStyle(
              fontSize: 10,
              color: Colors.black87,
            ),
          ),
        ],
      ),
    );
  }

  Widget buildSkillRow(String skill, bool matched) {
    final color = matched ? Colors.green : Colors.red;

    return Padding(
      padding: const EdgeInsets.only(bottom: 10),
      child: Row(
        children: [
          Icon(
            matched ? Icons.check_circle : Icons.cancel_outlined,
            color: color,
            size: 17,
          ),
          const SizedBox(width: 9),
          Expanded(
            child: Text(
              skill,
              style: const TextStyle(fontSize: 11),
            ),
          ),
          Text(
            matched ? 'Matched' : 'Missing',
            style: TextStyle(
              color: color,
              fontSize: 10,
              fontWeight: FontWeight.w600,
            ),
          ),
        ],
      ),
    );
  }

  Widget buildAnalysisResult() {
    final percentage = (matchPercentage * 100).round();

    return sectionCard(
      title: 'Your Skill Analysis',
      icon: Icons.analytics_outlined,
      child: Column(
        children: [
          SizedBox(
            height: 135,
            width: 135,
            child: Stack(
              alignment: Alignment.center,
              children: [
                SizedBox(
                  height: 120,
                  width: 120,
                  child: CircularProgressIndicator(
                    value: matchPercentage,
                    strokeWidth: 10,
                    backgroundColor: Colors.grey.shade200,
                    color: progressColor,
                    strokeCap: StrokeCap.round,
                  ),
                ),
                Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Text(
                      '$percentage%',
                      style: const TextStyle(
                        fontSize: 27,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                    const Text(
                      'Skill Match',
                      style: TextStyle(
                        fontSize: 10,
                        color: Colors.black54,
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),
          const SizedBox(height: 17),
          Row(
            children: [
              Expanded(
                child: buildCountCard(
                  'Matched',
                  matchedSkills.length,
                  Colors.green,
                ),
              ),
              const SizedBox(width: 10),
              Expanded(
                child: buildCountCard(
                  'Missing',
                  missingSkills.length,
                  Colors.red,
                ),
              ),
            ],
          ),
          const SizedBox(height: 20),
          Align(
            alignment: Alignment.centerLeft,
            child: Text(
              'Matched Skills (${matchedSkills.length})',
              style: const TextStyle(
                fontSize: 12,
                fontWeight: FontWeight.bold,
              ),
            ),
          ),
          const SizedBox(height: 11),
          if (matchedSkills.isEmpty)
            const Text(
              'No matching skills yet.',
              style: TextStyle(fontSize: 11),
            )
          else
            ...matchedSkills.map((skill) => buildSkillRow(skill, true)),
          const SizedBox(height: 12),
          const Divider(height: 1),
          const SizedBox(height: 15),
          Align(
            alignment: Alignment.centerLeft,
            child: Text(
              'Skills to Improve (${missingSkills.length})',
              style: const TextStyle(
                fontSize: 12,
                fontWeight: FontWeight.bold,
              ),
            ),
          ),
          const SizedBox(height: 11),
          if (missingSkills.isEmpty)
            const Text(
              'Great! You selected all required skills.',
              style: TextStyle(fontSize: 11),
            )
          else
            ...missingSkills.map((skill) => buildSkillRow(skill, false)),
          const SizedBox(height: 17),
          Container(
            width: double.infinity,
            padding: const EdgeInsets.all(12),
            decoration: BoxDecoration(
              color: const Color(0xFFF7F3FF),
              borderRadius: BorderRadius.circular(9),
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Row(
                  children: [
                    Icon(
                      Icons.lightbulb_outline,
                      size: 17,
                      color: Colors.orange,
                    ),
                    SizedBox(width: 7),
                    Text(
                      'Suggested Next Steps',
                      style: TextStyle(
                        fontSize: 12,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 10),
                if (missingSkills.isEmpty)
                  const Text(
                    'Review your skills and practise interview questions.',
                    style: TextStyle(fontSize: 11),
                  )
                else
                  ...missingSkills.map(
                    (skill) => Padding(
                      padding: const EdgeInsets.only(bottom: 8),
                      child: Row(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          const Icon(
                            Icons.arrow_right,
                            size: 17,
                            color: primary,
                          ),
                          Expanded(
                            child: Text(
                              'Start learning $skill with small projects.',
                              style: const TextStyle(fontSize: 11),
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
              ],
            ),
          ),
          const SizedBox(height: 9),
          const Text(
            'Note: Match percentage is based on your selected skills and sample role requirements.',
            style: TextStyle(
              fontSize: 10,
              color: Colors.grey,
            ),
          ),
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
          'Skill Gap Analysis',
          style: TextStyle(
            fontSize: 16,
            fontWeight: FontWeight.bold,
          ),
        ),
        backgroundColor: Colors.white,
        foregroundColor: const Color(0xFF252545),
        surfaceTintColor: Colors.white,
        elevation: 0,
      ),
      body: Center(
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 760),
          child: SingleChildScrollView(
            padding: const EdgeInsets.all(16),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Text(
                  'Analyze Your Skills',
                  style: TextStyle(
                    fontSize: 19,
                    fontWeight: FontWeight.bold,
                  ),
                ),
                const SizedBox(height: 5),
                const Text(
                  'Compare your current skills with your target job requirements.',
                  style: TextStyle(
                    fontSize: 11,
                    color: Colors.black54,
                  ),
                ),
                const SizedBox(height: 17),
                buildRoleSelector(),
                buildSkillSelector(),
                buildAnalysisResult(),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
