
import 'package:flutter/material.dart';
import 'package:firebase_core/firebase_core.dart';
import 'package:firebase_auth/firebase_auth.dart';

import 'firebase_options.dart';

import 'screens/auth/auth_screen.dart';
import 'screens/profile/profile_screen.dart';
import 'screens/projects/projects_screen.dart';
import 'screens/skills/skills_screen.dart';
import 'screens/resume/resume_builder_screen.dart';
import 'screens/jobs/job_analysis_screen.dart';
import 'screens/job/live_job_search_screen.dart';
import 'screens/jobs/job_application_tracker_screen.dart';
import 'screens/jobs/interview_preparation_screen.dart';
import 'screens/jobs/skill_gap_analysis_screen.dart';
import 'screens/jobs/learning_roadmap_screen.dart';
import 'screens/achievements/certificates_screen.dart';
import 'screens/tasks/calendar_tasks_screen.dart';
import 'screens/notes/notes_screen.dart';
import 'screens/github/github_screen.dart';
import 'screens/ai_assistant/ai_career_assistant_screen.dart';
import 'screens/admin/admin_dashboard_screen.dart';
import 'screens/public_portfolio/public_portfolio_screen.dart';
import 'screens/public_portfolio/portfolio_view_screen.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();

  await Firebase.initializeApp(
    options: DefaultFirebaseOptions.currentPlatform,
  );

  runApp(const MyDigitalLifeApp());
}

class MyDigitalLifeApp extends StatelessWidget {
  const MyDigitalLifeApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      debugShowCheckedModeBanner: false,
      title: 'My Digital Life',
      theme: ThemeData(
        useMaterial3: true,
        scaffoldBackgroundColor: const Color(0xFFF8F9FC),
        colorScheme: ColorScheme.fromSeed(
          seedColor: const Color(0xFF6558C8),
          surface: Colors.white,
        ),
        appBarTheme: const AppBarTheme(
          backgroundColor: Colors.white,
          surfaceTintColor: Colors.transparent,
          elevation: 0,
          centerTitle: false,
          titleTextStyle: TextStyle(
            fontSize: 19,
            fontWeight: FontWeight.w700,
            color: Color(0xFF25243A),
          ),
        ),
      ),
      onGenerateRoute: (settings) {
        final uri = Uri.tryParse(settings.name ?? '');

        if (uri != null &&
            uri.pathSegments.length == 2 &&
            uri.pathSegments.first == 'portfolio') {
          return MaterialPageRoute(
            settings: settings,
            builder: (_) => PortfolioViewScreen(
              userId: uri.pathSegments[1],
            ),
          );
        }

        return MaterialPageRoute(
          builder: (_) => const AuthGate(),
        );
      },
      home: const AuthGate(),
    );
  }
}

class AuthGate extends StatelessWidget {
  const AuthGate({super.key});

  @override
  Widget build(BuildContext context) {
    return StreamBuilder<User?>(
      stream: FirebaseAuth.instance.authStateChanges(),
      builder: (context, snapshot) {
        if (snapshot.connectionState == ConnectionState.waiting) {
          return const Scaffold(
            body: Center(child: CircularProgressIndicator()),
          );
        }

        if (snapshot.hasData) {
          return const DashboardScreen();
        }

        return const AuthScreen();
      },
    );
  }
}

class DashboardScreen extends StatelessWidget {
  const DashboardScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final List<DashboardItem> items = [
      DashboardItem(
        title: 'My Profile',
        subtitle: 'Personal information',
        icon: Icons.person_outline,
        color: const Color(0xFF3986D7),
        page: const ProfileScreen(),
      ),
      DashboardItem(
        title: 'My Projects',
        subtitle: 'Manage your projects',
        icon: Icons.work_outline,
        color: const Color(0xFFE99A35),
        page: const ProjectsScreen(),
      ),
      DashboardItem(
        title: 'My Skills',
        subtitle: 'Track your skills',
        icon: Icons.code,
        color: const Color(0xFF36A779),
        page: const SkillsScreen(),
      ),
      DashboardItem(
        title: 'Resume Builder',
        subtitle: 'Create and download resume',
        icon: Icons.description_outlined,
        color: const Color(0xFF8764CB),
        page: const ResumeBuilderScreen(),
      ),
      DashboardItem(
        title: 'Job Analysis',
        subtitle: 'Check your skill match',
        icon: Icons.analytics_outlined,
        color: const Color(0xFF269D9A),
        page: const JobAnalysisScreen(),
      ),
      DashboardItem(
        title: 'Live Job Search',
        subtitle: 'Explore job opportunities',
        icon: Icons.search,
        color: const Color(0xFFE47B42),
        page: const LiveJobSearchScreen(),
      ),
      DashboardItem(
        title: 'Job Application Tracker',
        subtitle: 'Track applied jobs',
        icon: Icons.track_changes,
        color: const Color(0xFF5369B8),
        page: const JobApplicationTrackerScreen(),
      ),
      DashboardItem(
        title: 'Interview Preparation',
        subtitle: 'Practice interview questions',
        icon: Icons.quiz_outlined,
        color: const Color(0xFFD66C9B),
        page: const InterviewPreparationScreen(),
      ),
      DashboardItem(
        title: 'Skill Gap Analysis',
        subtitle: 'Find skills to improve',
        icon: Icons.assessment_outlined,
        color: const Color(0xFF27A8B8),
        page: const SkillGapAnalysisScreen(),
      ),
      DashboardItem(
        title: 'Learning Roadmap',
        subtitle: 'Follow your learning path',
        icon: Icons.route_outlined,
        color: const Color(0xFF8060BD),
        page: const LearningRoadmapScreen(),
      ),
      DashboardItem(
        title: 'Certificates',
        subtitle: 'Manage your achievements',
        icon: Icons.workspace_premium_outlined,
        color: const Color(0xFFD49A32),
        page: const CertificatesScreen(),
      ),
      DashboardItem(
        title: 'Calendar & Tasks',
        subtitle: 'Manage tasks and deadlines',
        icon: Icons.calendar_month_outlined,
        color: const Color(0xFF4D82CB),
        page: const CalendarTasksScreen(),
      ),
      DashboardItem(
        title: 'Notes & File Storage',
        subtitle: 'Manage personal notes',
        icon: Icons.note_alt_outlined,
        color: const Color(0xFF9A775C),
        page: const NotesScreen(),
      ),
      DashboardItem(
        title: 'GitHub Integration',
        subtitle: 'Explore repositories',
        icon: Icons.code,
        color: const Color(0xFF444444),
        page: const GitHubScreen(),
      ),
      DashboardItem(
        title: 'AI Career Assistant',
        subtitle: 'Get career suggestions',
        icon: Icons.smart_toy_outlined,
        color: const Color(0xFF765AC6),
        page: const AiCareerAssistantScreen(),
      ),
      DashboardItem(
        title: 'Admin Dashboard',
        subtitle: 'View account analytics',
        icon: Icons.admin_panel_settings_outlined,
        color: const Color(0xFFD45C66),
        page: const AdminDashboardScreen(),
      ),
      DashboardItem(
        title: 'Public Portfolio',
        subtitle: 'Publish your portfolio',
        icon: Icons.public,
        color: const Color(0xFF586BC0),
        page: const PublicPortfolioScreen(),
      ),
    ];

    return Scaffold(
      appBar: AppBar(
        title: const Text('My Digital Life'),
        actions: [
          IconButton(
            tooltip: 'Logout',
            icon: const Icon(Icons.logout, size: 21),
            onPressed: () async {
              await FirebaseAuth.instance.signOut();
            },
          ),
          const SizedBox(width: 12),
        ],
      ),
      body: LayoutBuilder(
        builder: (context, constraints) {
          final width = constraints.maxWidth;

          final int columns = width >= 1100
              ? 4
              : width >= 750
                  ? 3
                  : width >= 480
                      ? 2
                      : 1;

          final double cardRatio =
              width < 480 ? 2.5 : 1.45;

          return SingleChildScrollView(
            padding: EdgeInsets.symmetric(
              horizontal: width < 600 ? 16 : 28,
              vertical: 24,
            ),
            child: Center(
              child: ConstrainedBox(
                constraints: const BoxConstraints(
                  maxWidth: 1450,
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const Text(
                      'Welcome Back!',
                      style: TextStyle(
                        fontSize: 25,
                        fontWeight: FontWeight.w700,
                        color: Color(0xFF25243A),
                      ),
                    ),
                    const SizedBox(height: 5),
                    const Text(
                      'Manage your career, skills and opportunities in one place.',
                      style: TextStyle(
                        fontSize: 13,
                        color: Color(0xFF777787),
                      ),
                    ),
                    const SizedBox(height: 24),

                    GridView.builder(
                      shrinkWrap: true,
                      physics:
                          const NeverScrollableScrollPhysics(),
                      itemCount: items.length,
                      gridDelegate:
                          SliverGridDelegateWithFixedCrossAxisCount(
                        crossAxisCount: columns,
                        crossAxisSpacing: 16,
                        mainAxisSpacing: 16,
                        childAspectRatio: cardRatio,
                      ),
                      itemBuilder: (context, index) {
                        final item = items[index];

                        return Material(
                          color: Colors.white,
                          borderRadius: BorderRadius.circular(14),
                          child: InkWell(
                            borderRadius:
                                BorderRadius.circular(14),
                            onTap: () {
                              Navigator.push(
                                context,
                                MaterialPageRoute(
                                  builder: (_) => item.page,
                                ),
                              );
                            },
                            child: Container(
                              padding: const EdgeInsets.all(15),
                              decoration: BoxDecoration(
                                borderRadius:
                                    BorderRadius.circular(14),
                                border: Border.all(
                                  color: const Color(0xFFECECF2),
                                ),
                              ),
                              child: Column(
                                crossAxisAlignment:
                                    CrossAxisAlignment.start,
                                mainAxisAlignment:
                                    MainAxisAlignment.center,
                                children: [
                                  Container(
                                    width: 39,
                                    height: 39,
                                    decoration: BoxDecoration(
                                      color: item.color.withValues(
                                        alpha: 0.10,
                                      ),
                                      borderRadius:
                                          BorderRadius.circular(11),
                                    ),
                                    child: Icon(
                                      item.icon,
                                      color: item.color,
                                      size: 21,
                                    ),
                                  ),
                                  const SizedBox(height: 11),
                                  Text(
                                    item.title,
                                    maxLines: 2,
                                    overflow: TextOverflow.ellipsis,
                                    style: const TextStyle(
                                      fontSize: 14,
                                      fontWeight: FontWeight.w700,
                                      color: Color(0xFF29283A),
                                    ),
                                  ),
                                  const SizedBox(height: 4),
                                  Expanded(
                                    child: Text(
                                      item.subtitle,
                                      maxLines: 2,
                                      overflow:
                                          TextOverflow.ellipsis,
                                      style: const TextStyle(
                                        fontSize: 11,
                                        height: 1.3,
                                        color: Color(0xFF858595),
                                      ),
                                    ),
                                  ),
                                  const Align(
                                    alignment:
                                        Alignment.centerRight,
                                    child: Icon(
                                      Icons.arrow_forward,
                                      size: 16,
                                      color: Color(0xFF777787),
                                    ),
                                  ),
                                ],
                              ),
                            ),
                          ),
                        );
                      },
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
}

class DashboardItem {
  final String title;
  final String subtitle;
  final IconData icon;
  final Color color;
  final Widget page;

  DashboardItem({
    required this.title,
    required this.subtitle,
    required this.icon,
    required this.color,
    required this.page,
  });
}
