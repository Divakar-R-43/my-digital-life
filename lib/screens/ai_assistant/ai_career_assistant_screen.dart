
import 'package:flutter/material.dart';

class AiCareerAssistantScreen extends StatefulWidget {
  const AiCareerAssistantScreen({super.key});

  @override
  State<AiCareerAssistantScreen> createState() =>
      _AiCareerAssistantScreenState();
}

class _AiCareerAssistantScreenState
    extends State<AiCareerAssistantScreen> {
  static const Color primary = Color(0xFF6C63C7);
  static const Color background = Color(0xFFF7F7FB);

  final TextEditingController _controller = TextEditingController();
  final ScrollController _scrollController = ScrollController();

  final List<Map<String, String>> _messages = [
    {
      'role': 'assistant',
      'message':
          'Hello! Welcome to My Digital Life Assistant. 👋\n\nYou can ask me about programming, studies, projects, career, resume, interviews and more.\n\nHow can I help you today?'
    }
  ];

  bool _isTyping = false;

  final List<Map<String, dynamic>> _quickQuestions = [
    {
      'title': 'Career',
      'icon': Icons.work_outline,
      'question': 'How can I become a software developer?'
    },
    {
      'title': 'Programming',
      'icon': Icons.code,
      'question': 'How do I start learning Python?'
    },
    {
      'title': 'Projects',
      'icon': Icons.folder_outlined,
      'question': 'Suggest some beginner programming projects.'
    },
    {
      'title': 'Interview',
      'icon': Icons.record_voice_over_outlined,
      'question': 'How should I prepare for an interview?'
    },
    {
      'title': 'Resume',
      'icon': Icons.description_outlined,
      'question': 'How can I improve my resume?'
    },
    {
      'title': 'Study',
      'icon': Icons.school_outlined,
      'question': 'Give me a daily study plan.'
    },
  ];

  String _generateResponse(String question) {
    final text = question.toLowerCase().trim();

    if (text.contains('hello') ||
        text.contains('hi') ||
        text == 'hey' ||
        text.contains('good morning') ||
        text.contains('good evening')) {
      return 'Hello! 👋\n\nWelcome! What would you like to learn or discuss today?';
    }

    if (text.contains('who are you') ||
        text.contains('your name') ||
        text.contains('what can you do')) {
      return 'I am My Digital Life Assistant. 🤖\n\nI can help with:\n\n• Programming and coding basics\n• College subjects and studies\n• Career guidance\n• Resume preparation\n• Interview preparation\n• Project ideas\n• Learning plans\n\nAsk me a question to get started!';
    }

    if (text.contains('thank')) {
      return 'You are welcome! 😊\n\nFeel free to ask another question whenever you need help.';
    }

    if (text.contains('bye') || text.contains('good night')) {
      return 'Goodbye! 👋\n\nKeep learning and practising. Have a great day!';
    }

    if (text.contains('python')) {
      return '🐍 Python Learning Guide\n\n1. Learn variables and data types.\n2. Understand if/else conditions.\n3. Practise loops.\n4. Learn functions.\n5. Understand lists, tuples and dictionaries.\n6. Learn OOP basics.\n7. Build small projects.\n\nBeginner projects:\n• Calculator\n• Number guessing game\n• To-do list\n• Student management system\n\nTip: Practise coding every day.';
    }

    if (text.contains('java') ||
        text.contains('programming') ||
        text.contains('coding') ||
        text.contains('code')) {
      return '💻 Programming Learning Guide\n\nStart with these concepts:\n\n1. Variables and data types\n2. Operators\n3. Conditions\n4. Loops\n5. Functions\n6. Arrays and collections\n7. Object-Oriented Programming\n8. Data Structures and Algorithms\n\nAfter learning the basics, build small projects and practise solving problems.';
    }

    if (text.contains('career') ||
        text.contains('software developer') ||
        text.contains('job') ||
        text.contains('internship')) {
      return '🚀 Career Guidance\n\nSoftware Developer Roadmap:\n\n1. Learn one programming language.\n2. Understand Data Structures and Algorithms.\n3. Learn database concepts and SQL.\n4. Learn Git and GitHub.\n5. Build 2–3 useful projects.\n6. Create a professional resume.\n7. Practise interview questions.\n8. Apply for internships and suitable jobs.\n\nRemember: Focus on fundamentals and practical projects.';
    }

    if (text.contains('resume') || text.contains('cv')) {
      return '📄 Resume Improvement Tips\n\n1. Add your name and contact details.\n2. Write a short career objective.\n3. Include your education.\n4. Mention technical skills you actually know.\n5. Add your best projects.\n6. Include GitHub and portfolio links.\n7. Keep formatting consistent.\n8. Check spelling and grammar.\n\nTip: Keep your resume clear and easy to read.';
    }

    if (text.contains('interview') ||
        text.contains('hr') ||
        text.contains('technical')) {
      return '🎯 Interview Preparation\n\nTechnical topics:\n\n• Programming fundamentals\n• OOP concepts\n• Data Structures\n• DBMS and SQL\n• Operating Systems\n• Computer Networks\n\nHR questions to practise:\n\n1. Tell me about yourself.\n2. Explain your project.\n3. What are your strengths?\n4. Why should we select you?\n5. What are your career goals?\n\nPractise explaining your answers in simple language.';
    }

    if (text.contains('project')) {
      return '🛠️ Beginner Project Ideas\n\n1. Student Management System\n2. Personal Portfolio Website\n3. Expense Tracker\n4. To-do List Application\n5. Weather Application\n6. Online Shopping Application\n7. Notes Application\n\nFor every project:\n\n• Identify the problem.\n• Design the UI.\n• Write the code.\n• Connect a database if needed.\n• Test the features.\n• Upload your work to GitHub.';
    }

    if (text.contains('html') ||
        text.contains('css') ||
        text.contains('javascript') ||
        text.contains('website') ||
        text.contains('web development')) {
      return '🌐 Web Development Roadmap\n\n1. HTML – Create webpage structure.\n2. CSS – Design and style webpages.\n3. JavaScript – Add interactivity.\n4. Responsive Design – Support mobile and desktop.\n5. Git and GitHub – Manage your code.\n6. Learn a framework such as React.\n7. Build and publish projects.\n\nStart with a simple personal portfolio website.';
    }

    if (text.contains('flutter') ||
        text.contains('android app') ||
        text.contains('mobile app')) {
      return '📱 Flutter Development Roadmap\n\n1. Learn Dart basics.\n2. Understand widgets.\n3. Learn Row, Column and Container.\n4. Understand navigation.\n5. Learn forms and validation.\n6. Connect Firebase.\n7. Learn API integration.\n8. Build complete applications.\n\nPractise by creating a Notes App or Task Manager.';
    }

    if (text.contains('database') ||
        text.contains('firebase') ||
        text.contains('sql')) {
      return '🗄️ Database Learning Guide\n\nLearn these concepts:\n\n1. What is a database?\n2. Tables and records.\n3. Primary and foreign keys.\n4. CRUD operations.\n5. SQL SELECT, INSERT, UPDATE and DELETE.\n6. Database relationships.\n7. Basic security rules.\n\nPractise using a small student management project.';
    }

    if (text.contains('study') ||
        text.contains('timetable') ||
        text.contains('schedule') ||
        text.contains('time management')) {
      return '📚 Simple Daily Study Plan\n\n• 30 minutes – Revise previous topics.\n• 60 minutes – Learn a new concept.\n• 45 minutes – Practise coding or exercises.\n• 30 minutes – Work on a project.\n• 15 minutes – Review what you learned.\n\nTake regular breaks and adjust the plan to your college schedule.';
    }

    if (text.contains('skill') || text.contains('learn')) {
      return '⭐ Useful Skills for a CSE Student\n\nTechnical skills:\n\n• Python or Java\n• Data Structures and Algorithms\n• HTML, CSS and JavaScript\n• SQL and databases\n• Git and GitHub\n• Problem solving\n\nProfessional skills:\n\n• Communication\n• Teamwork\n• Time management\n• Presentation\n\nLearn one skill at a time and practise it.';
    }

    if (text.contains('english') ||
        text.contains('grammar') ||
        text.contains('writing')) {
      return '📝 Improve Your English\n\n1. Read simple English articles.\n2. Learn a few new words every day.\n3. Write short paragraphs.\n4. Practise speaking regularly.\n5. Listen to English conversations.\n6. Learn basic grammar.\n\nYou can also send me a sentence and ask me to correct it.';
    }

    if (text.contains('math') ||
        text.contains('mathematics') ||
        text.contains('calculate')) {
      return '🔢 I can help with basic mathematics concepts.\n\nTry sending a specific maths problem with all its values. I can help explain the steps where the method is clear.';
    }

    if (text.contains('motivation') ||
        text.contains('lazy') ||
        text.contains('focus')) {
      return '🌟 A Small Reminder\n\nYou do not need to learn everything in one day.\n\n1. Choose one small task.\n2. Work on it without distractions.\n3. Take a short break.\n4. Review your progress.\n5. Continue consistently.\n\nSmall improvements add up over time.';
    }

    return 'I understood your question as:\n\n"$question"\n\nI am currently a basic offline assistant, so I do not have an AI model connected yet.\n\nI can currently help with:\n\n• Programming and coding\n• Python, Java and Flutter\n• Web development\n• College studies\n• Career and jobs\n• Resume and interviews\n• Project ideas\n• Learning plans\n\nFor questions outside these topics, we will need to connect a real AI service later.';
  }

  Future<void> _sendMessage() async {
    final question = _controller.text.trim();

    if (question.isEmpty || _isTyping) return;

    setState(() {
      _messages.add({
        'role': 'user',
        'message': question,
      });

      _controller.clear();
      _isTyping = true;
    });

    _scrollToBottom();

    await Future.delayed(const Duration(milliseconds: 400));

    if (!mounted) return;

    final response = _generateResponse(question);

    setState(() {
      _messages.add({
        'role': 'assistant',
        'message': response,
      });

      _isTyping = false;
    });

    _scrollToBottom();
  }

  void _askQuickQuestion(String question) {
    _controller.text = question;
    _sendMessage();
  }

  void _clearChat() {
    setState(() {
      _messages.clear();
      _messages.add({
        'role': 'assistant',
        'message':
            'Chat cleared! 👋\n\nHello again. What would you like to ask?'
      });
    });
  }

  void _scrollToBottom() {
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (_scrollController.hasClients) {
        _scrollController.animateTo(
          _scrollController.position.maxScrollExtent,
          duration: const Duration(milliseconds: 250),
          curve: Curves.easeOut,
        );
      }
    });
  }

  Widget _buildMessage(Map<String, String> message) {
    final isUser = message['role'] == 'user';

    return Align(
      alignment:
          isUser ? Alignment.centerRight : Alignment.centerLeft,
      child: Container(
        constraints: BoxConstraints(
          maxWidth: MediaQuery.of(context).size.width * 0.82,
        ),
        margin: const EdgeInsets.only(bottom: 12),
        padding: const EdgeInsets.all(13),
        decoration: BoxDecoration(
          color: isUser ? primary : Colors.white,
          borderRadius: BorderRadius.only(
            topLeft: const Radius.circular(13),
            topRight: const Radius.circular(13),
            bottomLeft: Radius.circular(isUser ? 13 : 3),
            bottomRight: Radius.circular(isUser ? 3 : 13),
          ),
          border: isUser
              ? null
              : Border.all(color: const Color(0xFFEAE9F1)),
        ),
        child: SelectableText(
          message['message'] ?? '',
          style: TextStyle(
            fontSize: 12,
            height: 1.5,
            color: isUser ? Colors.white : const Color(0xFF333247),
          ),
        ),
      ),
    );
  }

  Widget _buildQuickQuestions() {
    return Padding(
      padding: const EdgeInsets.fromLTRB(14, 10, 14, 5),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Text(
            'Try asking about',
            style: TextStyle(
              fontSize: 12,
              fontWeight: FontWeight.w700,
              color: Color(0xFF45445A),
            ),
          ),
          const SizedBox(height: 8),
          Wrap(
            spacing: 7,
            runSpacing: 7,
            children: _quickQuestions.map((item) {
              return ActionChip(
                onPressed: _isTyping
                    ? null
                    : () => _askQuickQuestion(item['question']),
                avatar: Icon(
                  item['icon'],
                  size: 15,
                  color: primary,
                ),
                label: Text(
                  item['title'],
                  style: const TextStyle(fontSize: 11),
                ),
                backgroundColor: Colors.white,
                side: const BorderSide(
                  color: Color(0xFFEAE9F1),
                ),
                visualDensity: VisualDensity.compact,
              );
            }).toList(),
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
        backgroundColor: Colors.white,
        surfaceTintColor: Colors.white,
        elevation: 0,
        title: const Row(
          children: [
            Icon(Icons.smart_toy_outlined, color: primary, size: 21),
            SizedBox(width: 9),
            Text(
              'My Digital Life Assistant',
              style: TextStyle(
                fontSize: 16,
                fontWeight: FontWeight.w700,
                color: Color(0xFF25243A),
              ),
            ),
          ],
        ),
        actions: [
          IconButton(
            tooltip: 'Clear chat',
            onPressed: _isTyping ? null : _clearChat,
            icon: const Icon(
              Icons.delete_sweep_outlined,
              color: primary,
            ),
          ),
        ],
      ),
      body: Center(
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 900),
          child: Column(
            children: [
              Container(
                width: double.infinity,
                padding: const EdgeInsets.symmetric(
                  horizontal: 12,
                  vertical: 9,
                ),
                color: const Color(0xFFF0EEFF),
                child: const Row(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    Icon(
                      Icons.auto_awesome,
                      size: 15,
                      color: primary,
                    ),
                    SizedBox(width: 7),
                    Text(
                      'Your personal learning and career assistant',
                      style: TextStyle(
                        fontSize: 11,
                        color: primary,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                  ],
                ),
              ),
              if (_messages.length == 1) _buildQuickQuestions(),
              Expanded(
                child: ListView.builder(
                  controller: _scrollController,
                  padding: const EdgeInsets.all(14),
                  itemCount:
                      _messages.length + (_isTyping ? 1 : 0),
                  itemBuilder: (context, index) {
                    if (_isTyping && index == _messages.length) {
                      return const Align(
                        alignment: Alignment.centerLeft,
                        child: Padding(
                          padding: EdgeInsets.all(12),
                          child: SizedBox(
                            width: 19,
                            height: 19,
                            child: CircularProgressIndicator(
                              strokeWidth: 2,
                              color: primary,
                            ),
                          ),
                        ),
                      );
                    }

                    return _buildMessage(_messages[index]);
                  },
                ),
              ),
              Container(
                padding: const EdgeInsets.fromLTRB(12, 9, 12, 12),
                decoration: const BoxDecoration(
                  color: Colors.white,
                  border: Border(
                    top: BorderSide(color: Color(0xFFEAE9F1)),
                  ),
                ),
                child: Row(
                  children: [
                    Expanded(
                      child: TextField(
                        controller: _controller,
                        minLines: 1,
                        maxLines: 4,
                        onSubmitted: (_) => _sendMessage(),
                        style: const TextStyle(fontSize: 13),
                        decoration: InputDecoration(
                          hintText: 'Ask anything...',
                          hintStyle: const TextStyle(fontSize: 12),
                          filled: true,
                          fillColor: background,
                          contentPadding: const EdgeInsets.symmetric(
                            horizontal: 15,
                            vertical: 11,
                          ),
                          border: OutlineInputBorder(
                            borderRadius: BorderRadius.circular(22),
                            borderSide: BorderSide.none,
                          ),
                        ),
                      ),
                    ),
                    const SizedBox(width: 8),
                    IconButton.filled(
                      onPressed: _isTyping ? null : _sendMessage,
                      icon: const Icon(Icons.send, size: 19),
                      style: IconButton.styleFrom(
                        backgroundColor: primary,
                        foregroundColor: Colors.white,
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
