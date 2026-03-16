import 'dart:math';
import 'package:flutter/material.dart';

class PracticeScreen extends StatefulWidget {
  const PracticeScreen({super.key});

  @override
  State<PracticeScreen> createState() => _PracticeScreenState();
}

class _PracticeScreenState extends State<PracticeScreen> {
  int _currentQuestion = 0;
  int _score = 0;
  bool _answered = false;
  int? _selectedIndex;
  late List<_QuizQuestion> _questions;

  static final _allQuestions = [
    _QuizQuestion(
      question: 'How do you sign the letter "A" in ISL?',
      options: [
        'Make a fist with thumb on the side of index finger',
        'Open hand with all fingers spread',
        'Touch thumb to each fingertip',
        'Cross your index and middle fingers',
      ],
      correctIndex: 0,
    ),
    _QuizQuestion(
      question: 'What does extending thumb, index, and pinky finger mean?',
      options: [
        'Rock and roll',
        'I Love You',
        'Number 3',
        'Letter W',
      ],
      correctIndex: 1,
    ),
    _QuizQuestion(
      question: 'How do you sign "Thank You"?',
      options: [
        'Wave your hand',
        'Clap your hands twice',
        'Touch chin with fingertips and move forward',
        'Make a thumbs up',
      ],
      correctIndex: 2,
    ),
    _QuizQuestion(
      question: 'What number is signed by making a V with index and middle fingers?',
      options: ['1', '2', '3', '5'],
      correctIndex: 1,
    ),
    _QuizQuestion(
      question: 'How do you sign "Hello"?',
      options: [
        'Snap your fingers',
        'Wave your open hand side to side',
        'Touch your forehead twice',
        'Make a fist and pump',
      ],
      correctIndex: 1,
    ),
    _QuizQuestion(
      question: 'The letter "L" is formed by extending which fingers?',
      options: [
        'Index and middle finger',
        'Thumb and pinky',
        'Thumb and index finger forming an L',
        'All fingers',
      ],
      correctIndex: 2,
    ),
    _QuizQuestion(
      question: 'How do you sign "Sorry"?',
      options: [
        'Touch chin and move hand down',
        'Make a fist and rub in circular motion on chest',
        'Wave both hands',
        'Cross arms over chest',
      ],
      correctIndex: 1,
    ),
    _QuizQuestion(
      question: 'How do you sign the number 5?',
      options: [
        'Make a fist',
        'Show 3 fingers',
        'Spread all five fingers open, palm forward',
        'Hook your index finger',
      ],
      correctIndex: 2,
    ),
    _QuizQuestion(
      question: 'What does "C" hand shape look like?',
      options: [
        'A closed fist',
        'Curved hand like holding a cup',
        'Flat hand',
        'Pointing finger',
      ],
      correctIndex: 1,
    ),
    _QuizQuestion(
      question: 'How do you sign "Help"?',
      options: [
        'Wave both hands above head',
        'Place fist on open palm and raise both upward',
        'Clap hands',
        'Tap shoulder twice',
      ],
      correctIndex: 1,
    ),
    _QuizQuestion(
      question: 'How do you sign "Eat" / "Food"?',
      options: [
        'Rub your stomach',
        'Point to your mouth',
        'Bring flattened O hand to mouth repeatedly',
        'Make a chewing motion',
      ],
      correctIndex: 2,
    ),
    _QuizQuestion(
      question: 'The letter "Z" in ISL fingerspelling is done by:',
      options: [
        'Making a Z shape with crossed fingers',
        'Tracing Z in the air with index finger',
        'Zigzag motion with whole hand',
        'Tapping thumb and pinky',
      ],
      correctIndex: 1,
    ),
  ];

  @override
  void initState() {
    super.initState();
    _questions = List.of(_allQuestions)..shuffle(Random());
    if (_questions.length > 8) _questions = _questions.sublist(0, 8);
  }

  void _onAnswer(int index) {
    if (_answered) return;
    setState(() {
      _selectedIndex = index;
      _answered = true;
      if (index == _questions[_currentQuestion].correctIndex) {
        _score++;
      }
    });
  }

  void _nextQuestion() {
    if (_currentQuestion < _questions.length - 1) {
      setState(() {
        _currentQuestion++;
        _answered = false;
        _selectedIndex = null;
      });
    } else {
      _showResult();
    }
  }

  void _showResult() {
    showDialog<void>(
      context: context,
      barrierDismissible: false,
      builder: (ctx) {
        final percentage = (_score / _questions.length * 100).round();
        final emoji = percentage >= 80
            ? 'Excellent!'
            : percentage >= 50
                ? 'Good job!'
                : 'Keep practicing!';
        return AlertDialog(
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
          title: Text(emoji, textAlign: TextAlign.center),
          content: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Container(
                width: 100,
                height: 100,
                decoration: BoxDecoration(
                  gradient: LinearGradient(
                    colors: percentage >= 50
                        ? [const Color(0xFF10B981), const Color(0xFF34D399)]
                        : [const Color(0xFFF59E0B), const Color(0xFFF97316)],
                  ),
                  shape: BoxShape.circle,
                ),
                child: Center(
                  child: Text(
                    '$percentage%',
                    style: const TextStyle(
                      color: Colors.white,
                      fontSize: 28,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                ),
              ),
              const SizedBox(height: 16),
              Text(
                'You scored $_score out of ${_questions.length}',
                style: Theme.of(ctx).textTheme.titleMedium,
                textAlign: TextAlign.center,
              ),
            ],
          ),
          actions: [
            TextButton(
              onPressed: () {
                Navigator.of(ctx).pop();
                setState(() {
                  _questions.shuffle(Random());
                  _currentQuestion = 0;
                  _score = 0;
                  _answered = false;
                  _selectedIndex = null;
                });
              },
              child: const Text('Try Again'),
            ),
            FilledButton(
              onPressed: () {
                Navigator.of(ctx).pop();
                Navigator.of(context).pop();
              },
              child: const Text('Done'),
            ),
          ],
        );
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final q = _questions[_currentQuestion];
    return Scaffold(
      appBar: AppBar(
        title: Text('Question ${_currentQuestion + 1} of ${_questions.length}'),
        centerTitle: true,
      ),
      body: Column(
        children: [
          LinearProgressIndicator(
            value: (_currentQuestion + 1) / _questions.length,
            backgroundColor: theme.colorScheme.surfaceContainerHighest,
            color: const Color(0xFFEC4899),
            minHeight: 4,
          ),
          Expanded(
            child: SingleChildScrollView(
              padding: const EdgeInsets.all(24),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  Container(
                    padding: const EdgeInsets.all(20),
                    decoration: BoxDecoration(
                      gradient: const LinearGradient(
                        colors: [Color(0xFFEC4899), Color(0xFFF43F5E)],
                      ),
                      borderRadius: BorderRadius.circular(20),
                    ),
                    child: Row(
                      children: [
                        Container(
                          padding: const EdgeInsets.all(10),
                          decoration: BoxDecoration(
                            color: Colors.white.withOpacity(0.2),
                            borderRadius: BorderRadius.circular(12),
                          ),
                          child: const Icon(Icons.quiz, color: Colors.white, size: 24),
                        ),
                        const SizedBox(width: 16),
                        Expanded(
                          child: Text(
                            q.question,
                            style: const TextStyle(
                              color: Colors.white,
                              fontSize: 16,
                              fontWeight: FontWeight.w600,
                              height: 1.4,
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(height: 24),
                  ...List.generate(q.options.length, (i) {
                    final isCorrect = i == q.correctIndex;
                    final isSelected = _selectedIndex == i;
                    Color? cardColor;
                    Color? borderColor;
                    if (_answered) {
                      if (isCorrect) {
                        cardColor = const Color(0xFF10B981).withOpacity(0.1);
                        borderColor = const Color(0xFF10B981);
                      } else if (isSelected) {
                        cardColor = const Color(0xFFF43F5E).withOpacity(0.1);
                        borderColor = const Color(0xFFF43F5E);
                      }
                    }
                    return Padding(
                      padding: const EdgeInsets.only(bottom: 12),
                      child: Material(
                        color: cardColor ?? theme.colorScheme.surfaceContainerHighest.withOpacity(0.5),
                        borderRadius: BorderRadius.circular(14),
                        child: InkWell(
                          borderRadius: BorderRadius.circular(14),
                          onTap: _answered ? null : () => _onAnswer(i),
                          child: Container(
                            padding: const EdgeInsets.all(16),
                            decoration: BoxDecoration(
                              borderRadius: BorderRadius.circular(14),
                              border: borderColor != null
                                  ? Border.all(color: borderColor, width: 2)
                                  : isSelected && !_answered
                                      ? Border.all(color: theme.colorScheme.primary, width: 2)
                                      : null,
                            ),
                            child: Row(
                              children: [
                                Container(
                                  width: 32,
                                  height: 32,
                                  decoration: BoxDecoration(
                                    color: _answered && isCorrect
                                        ? const Color(0xFF10B981)
                                        : _answered && isSelected
                                            ? const Color(0xFFF43F5E)
                                            : theme.colorScheme.surfaceContainerHighest,
                                    shape: BoxShape.circle,
                                  ),
                                  child: Center(
                                    child: _answered && (isCorrect || isSelected)
                                        ? Icon(
                                            isCorrect ? Icons.check : Icons.close,
                                            color: Colors.white,
                                            size: 18,
                                          )
                                        : Text(
                                            String.fromCharCode(65 + i),
                                            style: TextStyle(
                                              fontWeight: FontWeight.bold,
                                              color: theme.colorScheme.onSurface,
                                            ),
                                          ),
                                  ),
                                ),
                                const SizedBox(width: 14),
                                Expanded(
                                  child: Text(
                                    q.options[i],
                                    style: theme.textTheme.bodyLarge,
                                  ),
                                ),
                              ],
                            ),
                          ),
                        ),
                      ),
                    );
                  }),
                ],
              ),
            ),
          ),
          if (_answered)
            SafeArea(
              child: Padding(
                padding: const EdgeInsets.all(20),
                child: SizedBox(
                  width: double.infinity,
                  child: FilledButton(
                    onPressed: _nextQuestion,
                    style: FilledButton.styleFrom(
                      padding: const EdgeInsets.symmetric(vertical: 16),
                      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
                    ),
                    child: Text(
                      _currentQuestion < _questions.length - 1 ? 'Next Question' : 'See Results',
                      style: const TextStyle(fontSize: 16),
                    ),
                  ),
                ),
              ),
            ),
        ],
      ),
    );
  }
}

class _QuizQuestion {
  final String question;
  final List<String> options;
  final int correctIndex;

  const _QuizQuestion({
    required this.question,
    required this.options,
    required this.correctIndex,
  });
}
