
import 'package:flutter/material.dart';

class InterviewPreparationScreen extends StatefulWidget {
  const InterviewPreparationScreen({super.key});

  @override
  State<InterviewPreparationScreen> createState() =>
      _InterviewPreparationScreenState();
}

class _InterviewPreparationScreenState
    extends State<InterviewPreparationScreen> {
  static const Color primary = Color(0xFF6750A4);
  static const Color background = Color(0xFFF7F7FB);

  String selectedCategory = 'Technical';
  int currentQuestion = 0;
  int score = 0;
  int? selectedAnswer;
  bool answered = false;

  final Map<String, List<Map<String, dynamic>>> questions = {
    'Technical': [
      {
        'question': 'What is Flutter?',
        'options': [
          'A database',
          'An open-source UI framework',
          'A programming language',
          'An operating system'
        ],
        'answer': 1,
        'explanation':
            'Flutter is an open-source UI framework developed by Google.'
      },
      {
        'question': 'Which language is used in Flutter?',
        'options': ['Java', 'Python', 'Dart', 'C++'],
        'answer': 2,
        'explanation':
            'Flutter applications are primarily written in Dart.'
      },
      {
        'question': 'What is OOP?',
        'options': [
          'Object Oriented Programming',
          'Online Operating Program',
          'Open Output Process',
          'Object Order Protocol'
        ],
        'answer': 0,
        'explanation':
            'OOP is a programming approach based on objects and classes.'
      },
      {
        'question': 'Which keyword creates a constant in Dart?',
        'options': ['var', 'final', 'const', 'static'],
        'answer': 2,
        'explanation':
            'The const keyword creates a compile-time constant.'
      },
      {
        'question': 'What does API stand for?',
        'options': [
          'Application Programming Interface',
          'Advanced Program Internet',
          'Application Process Input',
          'Automatic Programming Integration'
        ],
        'answer': 0,
        'explanation':
            'API stands for Application Programming Interface.'
      },
    ],
    'HR': [
      {
        'question': 'Tell me about yourself.',
        'options': [
          'Give a short professional introduction',
          'Talk only about hobbies',
          'Say nothing',
          'Discuss unrelated topics'
        ],
        'answer': 0,
        'explanation':
            'Introduce your education, skills, projects and career goals.'
      },
      {
        'question': 'Why should we hire you?',
        'options': [
          'Because I need a job',
          'I have relevant skills and willingness to learn',
          'I do not know',
          'Because everyone is applying'
        ],
        'answer': 1,
        'explanation':
            'Connect your skills, projects and learning attitude to the role.'
      },
      {
        'question': 'What is your strength?',
        'options': [
          'I never learn',
          'I avoid teamwork',
          'I am willing to learn and solve problems',
          'I do not like challenges'
        ],
        'answer': 2,
        'explanation':
            'Mention a genuine strength and support it with an example.'
      },
      {
        'question': 'Where do you see yourself in five years?',
        'options': [
          'I have no goals',
          'I want to grow professionally and improve my skills',
          'I do not want to learn',
          'I have no idea'
        ],
        'answer': 1,
        'explanation':
            'Explain realistic career growth and continuous learning goals.'
      },
      {
        'question': 'How do you handle mistakes?',
        'options': [
          'Blame others',
          'Ignore them',
          'Learn from them and improve',
          'Hide them'
        ],
        'answer': 2,
        'explanation':
            'Accept responsibility, understand the issue and improve.'
      },
    ],
  };

  List<Map<String, dynamic>> get currentQuestions =>
      questions[selectedCategory]!;

  void selectCategory(String category) {
    setState(() {
      selectedCategory = category;
      currentQuestion = 0;
      score = 0;
      selectedAnswer = null;
      answered = false;
    });
  }

  void checkAnswer() {
    if (selectedAnswer == null || answered) return;

    setState(() {
      answered = true;

      if (selectedAnswer == currentQuestions[currentQuestion]['answer']) {
        score++;
      }
    });
  }

  void nextQuestion() {
    setState(() {
      if (currentQuestion < currentQuestions.length - 1) {
        currentQuestion++;
        selectedAnswer = null;
        answered = false;
      } else {
        currentQuestion = currentQuestions.length;
      }
    });
  }

  void restartQuiz() {
    setState(() {
      currentQuestion = 0;
      score = 0;
      selectedAnswer = null;
      answered = false;
    });
  }

  Widget categoryButton(String category, IconData icon) {
    final isSelected = selectedCategory == category;

    return Expanded(
      child: InkWell(
        borderRadius: BorderRadius.circular(10),
        onTap: () => selectCategory(category),
        child: Container(
          padding: const EdgeInsets.symmetric(vertical: 12),
          decoration: BoxDecoration(
            color: isSelected ? primary : Colors.white,
            borderRadius: BorderRadius.circular(10),
            border: Border.all(
              color: isSelected ? primary : const Color(0xFFE8E5EF),
            ),
          ),
          child: Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Icon(
                icon,
                size: 17,
                color: isSelected ? Colors.white : primary,
              ),
              const SizedBox(width: 7),
              Text(
                category,
                style: TextStyle(
                  fontSize: 12,
                  fontWeight: FontWeight.w600,
                  color: isSelected ? Colors.white : Colors.black87,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget buildQuestion() {
    final question = currentQuestions[currentQuestion];
    final options = question['options'] as List<String>;
    final correctAnswer = question['answer'] as int;

    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(17),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(13),
        border: Border.all(color: const Color(0xFFEAE8F0)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(
                'QUESTION ${currentQuestion + 1}',
                style: const TextStyle(
                  fontSize: 10,
                  color: primary,
                  fontWeight: FontWeight.bold,
                  letterSpacing: 0.5,
                ),
              ),
              Text(
                '${currentQuestion + 1} / ${currentQuestions.length}',
                style: const TextStyle(
                  fontSize: 11,
                  color: Colors.grey,
                  fontWeight: FontWeight.w600,
                ),
              ),
            ],
          ),
          const SizedBox(height: 10),
          ClipRRect(
            borderRadius: BorderRadius.circular(10),
            child: LinearProgressIndicator(
              value: (currentQuestion + 1) / currentQuestions.length,
              minHeight: 5,
              color: primary,
              backgroundColor: const Color(0xFFECEAF2),
            ),
          ),
          const SizedBox(height: 19),
          Text(
            question['question'],
            style: const TextStyle(
              fontSize: 16,
              fontWeight: FontWeight.bold,
              height: 1.4,
            ),
          ),
          const SizedBox(height: 15),

          ...List.generate(options.length, (index) {
            final isCorrect = index == correctAnswer;
            final isSelected = selectedAnswer == index;

            Color cardColor = Colors.white;
            Color borderColor = const Color(0xFFE5E3EA);
            Color iconColor = Colors.grey;

            if (answered && isCorrect) {
              cardColor = Colors.green.shade50;
              borderColor = Colors.green;
              iconColor = Colors.green;
            } else if (answered && isSelected && !isCorrect) {
              cardColor = Colors.red.shade50;
              borderColor = Colors.red;
              iconColor = Colors.red;
            } else if (isSelected) {
              cardColor = const Color(0xFFF0ECFA);
              borderColor = primary;
              iconColor = primary;
            }

            return InkWell(
              borderRadius: BorderRadius.circular(9),
              onTap: answered
                  ? null
                  : () {
                      setState(() {
                        selectedAnswer = index;
                      });
                    },
              child: Container(
                width: double.infinity,
                margin: const EdgeInsets.only(bottom: 9),
                padding: const EdgeInsets.symmetric(
                  horizontal: 12,
                  vertical: 12,
                ),
                decoration: BoxDecoration(
                  color: cardColor,
                  borderRadius: BorderRadius.circular(9),
                  border: Border.all(color: borderColor),
                ),
                child: Row(
                  children: [
                    Container(
                      width: 23,
                      height: 23,
                      alignment: Alignment.center,
                      decoration: BoxDecoration(
                        color: cardColor,
                        shape: BoxShape.circle,
                        border: Border.all(color: borderColor),
                      ),
                      child: Text(
                        String.fromCharCode(65 + index),
                        style: TextStyle(
                          fontSize: 10,
                          fontWeight: FontWeight.bold,
                          color: iconColor,
                        ),
                      ),
                    ),
                    const SizedBox(width: 10),
                    Expanded(
                      child: Text(
                        options[index],
                        style: const TextStyle(
                          fontSize: 12,
                          height: 1.3,
                        ),
                      ),
                    ),
                    if (answered && isCorrect)
                      const Icon(
                        Icons.check_circle,
                        size: 18,
                        color: Colors.green,
                      ),
                    if (answered && isSelected && !isCorrect)
                      const Icon(
                        Icons.cancel,
                        size: 18,
                        color: Colors.red,
                      ),
                  ],
                ),
              ),
            );
          }),

          if (answered) ...[
            const SizedBox(height: 5),
            Container(
              width: double.infinity,
              padding: const EdgeInsets.all(11),
              decoration: BoxDecoration(
                color: selectedAnswer == correctAnswer
                    ? Colors.green.shade50
                    : Colors.orange.shade50,
                borderRadius: BorderRadius.circular(9),
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    selectedAnswer == correctAnswer
                        ? 'Correct Answer!'
                        : 'Correct answer: ${options[correctAnswer]}',
                    style: TextStyle(
                      fontSize: 12,
                      fontWeight: FontWeight.bold,
                      color: selectedAnswer == correctAnswer
                          ? Colors.green.shade800
                          : Colors.deepOrange,
                    ),
                  ),
                  const SizedBox(height: 5),
                  Text(
                    question['explanation'],
                    style: const TextStyle(
                      fontSize: 11,
                      height: 1.4,
                      color: Colors.black87,
                    ),
                  ),
                ],
              ),
            ),
          ],

          const SizedBox(height: 16),
          SizedBox(
            width: double.infinity,
            height: 41,
            child: ElevatedButton(
              onPressed: answered
                  ? nextQuestion
                  : selectedAnswer == null
                      ? null
                      : checkAnswer,
              style: ElevatedButton.styleFrom(
                backgroundColor: primary,
                foregroundColor: Colors.white,
                disabledBackgroundColor: Colors.grey.shade300,
                elevation: 0,
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(9),
                ),
              ),
              child: Text(
                answered ? 'Next Question' : 'Check Answer',
                style: const TextStyle(
                  fontSize: 12,
                  fontWeight: FontWeight.w600,
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget buildResult() {
    final percentage =
        (score / currentQuestions.length * 100).round();

    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(22),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: const Color(0xFFEAE8F0)),
      ),
      child: Column(
        children: [
          Container(
            height: 65,
            width: 65,
            decoration: BoxDecoration(
              color: const Color(0xFFFFF3DB),
              borderRadius: BorderRadius.circular(20),
            ),
            child: const Icon(
              Icons.emoji_events,
              size: 36,
              color: Colors.orange,
            ),
          ),
          const SizedBox(height: 14),
          const Text(
            'Quiz Completed!',
            style: TextStyle(
              fontSize: 19,
              fontWeight: FontWeight.bold,
            ),
          ),
          const SizedBox(height: 12),
          Text(
            '$score / ${currentQuestions.length}',
            style: const TextStyle(
              fontSize: 32,
              fontWeight: FontWeight.bold,
              color: primary,
            ),
          ),
          Text(
            'Your Score: $percentage%',
            style: const TextStyle(
              fontSize: 12,
              color: Colors.black54,
            ),
          ),
          const SizedBox(height: 15),
          ClipRRect(
            borderRadius: BorderRadius.circular(10),
            child: LinearProgressIndicator(
              value: percentage / 100,
              minHeight: 7,
              color: primary,
              backgroundColor: const Color(0xFFECEAF2),
            ),
          ),
          const SizedBox(height: 15),
          Text(
            percentage >= 80
                ? 'Excellent work! Keep practising.'
                : percentage >= 50
                    ? 'Good effort! More practice will help.'
                    : 'Keep learning. You can improve with practice.',
            textAlign: TextAlign.center,
            style: const TextStyle(
              fontSize: 12,
              height: 1.4,
            ),
          ),
          const SizedBox(height: 19),
          SizedBox(
            width: double.infinity,
            height: 41,
            child: ElevatedButton.icon(
              onPressed: restartQuiz,
              icon: const Icon(Icons.refresh, size: 16),
              label: const Text(
                'Restart Quiz',
                style: TextStyle(fontSize: 12),
              ),
              style: ElevatedButton.styleFrom(
                backgroundColor: primary,
                foregroundColor: Colors.white,
                elevation: 0,
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(9),
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final isFinished = currentQuestion >= currentQuestions.length;

    return Scaffold(
      backgroundColor: background,
      appBar: AppBar(
        title: const Text(
          'Interview Preparation',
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
                  'Interview Practice',
                  style: TextStyle(
                    fontSize: 19,
                    fontWeight: FontWeight.bold,
                  ),
                ),
                const SizedBox(height: 5),
                const Text(
                  'Practice questions and improve your confidence.',
                  style: TextStyle(
                    fontSize: 11,
                    color: Colors.black54,
                  ),
                ),
                const SizedBox(height: 18),
                Row(
                  children: [
                    categoryButton('Technical', Icons.code),
                    const SizedBox(width: 10),
                    categoryButton('HR', Icons.people_outline),
                  ],
                ),
                const SizedBox(height: 16),
                if (isFinished) buildResult() else buildQuestion(),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
