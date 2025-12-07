// screens/quiz/quiz_screen.dart
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:go_router/go_router.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import '../../providers/quiz_provider.dart';
import '../../providers/purchase_provider.dart';
import '../../providers/auth_provider.dart';
import '../../models/quiz_model.dart';
import '../../widgets/loading_widget.dart';

class QuizScreen extends StatefulWidget {
  final String quizId;

  const QuizScreen({super.key, required this.quizId});

  @override
  State<QuizScreen> createState() => _QuizScreenState();
}

class _QuizScreenState extends State<QuizScreen> {
  final FirebaseFirestore _firestore = FirebaseFirestore.instance;
  final PurchaseProvider _purchaseProvider = PurchaseProvider();
  
  Quiz? _quiz;
  bool _owns = false;
  bool _isLoading = true;
  Map<String, int?> _answers = {};
  QuizResult? _result;
  int _attemptsCount = 0;

  @override
  void initState() {
    super.initState();
    _loadQuiz();
  }

  Future<void> _loadQuiz() async {
    final user = context.read<AuthProvider>().user;
    if (user == null) {
      context.go('/');
      return;
    }

    final quiz = await context.read<QuizProvider>().getQuizById(widget.quizId);
    if (quiz == null) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Quiz introuvable')),
        );
        context.pop();
      }
      return;
    }

    final hasAccess = await _purchaseProvider.userOwnsCourse(user.uid, quiz.courseId);
    
    // Load attempts
    final attemptsQuery = await _firestore
        .collection('quizAttempts')
        .where('quizId', isEqualTo: widget.quizId)
        .where('userId', isEqualTo: user.uid)
        .get();

    // Initialize answers
    final initialAnswers = <String, int?>{};
    for (var question in quiz.questions) {
      initialAnswers[question.id] = null;
    }

    setState(() {
      _quiz = quiz;
      _owns = hasAccess;
      _attemptsCount = attemptsQuery.docs.length;
      _answers = initialAnswers;
      _isLoading = false;
    });
  }

  @override
  Widget build(BuildContext context) {
    if (_isLoading) {
      return const Scaffold(
        body: LoadingWidget(message: 'Chargement du quiz...'),
      );
    }

    if (_quiz == null) {
      return Scaffold(
        appBar: AppBar(title: const Text('Quiz')),
        body: const Center(child: Text('Quiz introuvable')),
      );
    }

    final remainingAttempts = _quiz!.maxAttempts != null
        ? (_quiz!.maxAttempts! - _attemptsCount)
        : null;

    return Scaffold(
      appBar: AppBar(
        title: Text(_quiz!.title),
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Quiz info
            Card(
              child: Padding(
                padding: const EdgeInsets.all(16),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      _quiz!.description,
                      style: Theme.of(context).textTheme.bodyLarge,
                    ),
                    const SizedBox(height: 12),
                    Text(
                      'Tentatives: $_attemptsCount / ${_quiz!.maxAttempts ?? '∞'}',
                      style: TextStyle(color: Colors.grey[600]),
                    ),
                    if (remainingAttempts != null)
                      Text(
                        'Restantes: $remainingAttempts',
                        style: TextStyle(
                          color: remainingAttempts > 0 ? Colors.green : Colors.red,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                  ],
                ),
              ),
            ),

            const SizedBox(height: 16),

            // Warning if not owned
            if (!_owns)
              Container(
                width: double.infinity,
                padding: const EdgeInsets.all(16),
                decoration: BoxDecoration(
                  color: Colors.red[100],
                  borderRadius: BorderRadius.circular(12),
                ),
                child: Row(
                  children: [
                    const Icon(Icons.lock, color: Colors.red),
                    const SizedBox(width: 12),
                    const Expanded(
                      child: Text(
                        '🔒 Vous devez acheter ce cours pour passer le quiz.',
                      ),
                    ),
                    ElevatedButton(
                      onPressed: () =>
                          context.push('/payment?courseId=${_quiz!.courseId}'),
                      child: const Text('🛒 Acheter'),
                    ),
                  ],
                ),
              )
            else if (_result != null)
              _buildResultView()
            else if (remainingAttempts != null && remainingAttempts <= 0)
              Container(
                width: double.infinity,
                padding: const EdgeInsets.all(16),
                decoration: BoxDecoration(
                  color: Colors.red[100],
                  borderRadius: BorderRadius.circular(12),
                ),
                child: Column(
                  children: [
                    const Icon(Icons.error, color: Colors.red, size: 48),
                    const SizedBox(height: 12),
                    const Text(
                      '❌ Vous avez atteint le nombre maximum de tentatives.',
                      textAlign: TextAlign.center,
                      style: TextStyle(fontWeight: FontWeight.bold),
                    ),
                    const SizedBox(height: 16),
                    ElevatedButton(
                      onPressed: () => context.pop(),
                      child: const Text('← Retour'),
                    ),
                  ],
                ),
              )
            else
              _buildQuizForm(),
          ],
        ),
      ),
    );
  }

  Widget _buildQuizForm() {
    return Column(
      children: [
        ..._quiz!.questions.asMap().entries.map((entry) {
          final index = entry.key;
          final question = entry.value;
          return Card(
            margin: const EdgeInsets.only(bottom: 16),
            child: Padding(
              padding: const EdgeInsets.all(16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    'Q${index + 1}. ${question.text}',
                    style: const TextStyle(
                      fontWeight: FontWeight.bold,
                      fontSize: 16,
                    ),
                  ),
                  const SizedBox(height: 12),
                  ...question.choices.asMap().entries.map((choiceEntry) {
                    final choiceIndex = choiceEntry.key;
                    final choice = choiceEntry.value;
                    return RadioListTile<int>(
                      title: Text(choice),
                      value: choiceIndex,
                      groupValue: _answers[question.id],
                      onChanged: (value) {
                        setState(() {
                          _answers[question.id] = value;
                        });
                      },
                    );
                  }),
                ],
              ),
            ),
          );
        }),
        const SizedBox(height: 16),
        Row(
          children: [
            Expanded(
              child: ElevatedButton(
                onPressed: _handleSubmit,
                style: ElevatedButton.styleFrom(
                  padding: const EdgeInsets.symmetric(vertical: 16),
                ),
                child: const Text(
                  '✅ Soumettre',
                  style: TextStyle(fontSize: 16),
                ),
              ),
            ),
            const SizedBox(width: 12),
            ElevatedButton(
              onPressed: () => context.push('/quiz-history'),
              style: ElevatedButton.styleFrom(
                padding: const EdgeInsets.symmetric(
                  horizontal: 24,
                  vertical: 16,
                ),
                backgroundColor: Colors.grey[600],
              ),
              child: const Icon(Icons.history),
            ),
          ],
        ),
      ],
    );
  }

  Widget _buildResultView() {
    final result = _result!;
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(24),
        child: Column(
          children: [
            Icon(
              result.passed ? Icons.check_circle : Icons.cancel,
              size: 80,
              color: result.passed ? Colors.green : Colors.red,
            ),
            const SizedBox(height: 16),
            Text(
              result.passed ? '✅ Réussi' : '❌ Échoué',
              style: TextStyle(
                fontSize: 24,
                fontWeight: FontWeight.bold,
                color: result.passed ? Colors.green : Colors.red,
              ),
            ),
            const SizedBox(height: 8),
            Text(
              'Score: ${result.score}% (${result.correctCount}/${result.total})',
              style: const TextStyle(fontSize: 18),
            ),
            const Divider(height: 32),
            ...result.details.asMap().entries.map((entry) {
              final index = entry.key;
              final detail = entry.value;
              final question = _quiz!.questions[index];
              return Card(
                margin: const EdgeInsets.only(bottom: 12),
                color: detail.isCorrect ? Colors.green[50] : Colors.red[50],
                child: Padding(
                  padding: const EdgeInsets.all(12),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        'Q${index + 1}. ${question.text}',
                        style: const TextStyle(fontWeight: FontWeight.bold),
                      ),
                      const SizedBox(height: 8),
                      ...question.choices.asMap().entries.map((choiceEntry) {
                        final choiceIndex = choiceEntry.key;
                        final choice = choiceEntry.value;
                        final isCorrect = choiceIndex == detail.correctAnswerIndex;
                        final wasSelected = choiceIndex == detail.selectedIndex;
                        return Padding(
                          padding: const EdgeInsets.symmetric(vertical: 4),
                          child: Row(
                            children: [
                              Icon(
                                isCorrect
                                    ? Icons.check_circle
                                    : (wasSelected ? Icons.cancel : Icons.circle_outlined),
                                color: isCorrect
                                    ? Colors.green
                                    : (wasSelected ? Colors.red : Colors.grey),
                                size: 20,
                              ),
                              const SizedBox(width: 8),
                              Expanded(
                                child: Text(
                                  choice,
                                  style: TextStyle(
                                    fontWeight: isCorrect || wasSelected
                                        ? FontWeight.bold
                                        : FontWeight.normal,
                                  ),
                                ),
                              ),
                            ],
                          ),
                        );
                      }),
                      if (question.explanation.isNotEmpty) ...[
                        const SizedBox(height: 8),
                        Container(
                          padding: const EdgeInsets.all(12),
                          decoration: BoxDecoration(
                            color: Colors.blue[50],
                            borderRadius: BorderRadius.circular(8),
                          ),
                          child: Row(
                            children: [
                              const Icon(Icons.lightbulb, color: Colors.blue),
                              const SizedBox(width: 8),
                              Expanded(
                                child: Text(
                                  question.explanation,
                                  style: const TextStyle(fontStyle: FontStyle.italic),
                                ),
                              ),
                            ],
                          ),
                        ),
                      ],
                    ],
                  ),
                ),
              );
            }),
            const SizedBox(height: 16),
            Row(
              children: [
                Expanded(
                  child: ElevatedButton(
                    onPressed: () => context.push('/quiz-history'),
                    style: ElevatedButton.styleFrom(
                      backgroundColor: Colors.grey[600],
                    ),
                    child: const Text('📊 Historique'),
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: ElevatedButton(
                    onPressed: () => context.pop(),
                    child: const Text('← Retour'),
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }

  Future<void> _handleSubmit() async {
    if (!_owns) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Vous devez acheter ce cours pour passer le quiz'),
        ),
      );
      return;
    }

    // Check if all questions answered
    final unanswered = _answers.values.where((v) => v == null).length;
    if (unanswered > 0) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('$unanswered question(s) sans réponse'),
        ),
      );
      return;
    }

    try {
      final user = context.read<AuthProvider>().user!;
      
      // Evaluate
      int correctCount = 0;
      final details = <QuestionResult>[];
      
      for (var i = 0; i < _quiz!.questions.length; i++) {
        final question = _quiz!.questions[i];
        final selectedIndex = _answers[question.id];
        final isCorrect = selectedIndex == question.correctAnswerIndex;
        
        if (isCorrect) correctCount++;
        
        details.add(QuestionResult(
          questionId: question.id,
          selectedIndex: selectedIndex,
          correctAnswerIndex: question.correctAnswerIndex,
          isCorrect: isCorrect,
          explanation: question.explanation,
        ));
      }
      
      final score = (_quiz!.questions.length > 0)
          ? ((correctCount / _quiz!.questions.length) * 100).round()
          : 0;
      final passed = score >= _quiz!.passScore;
      
      // Save attempt
      await _firestore.collection('quizAttempts').add({
        'quizId': widget.quizId,
        'userId': user.uid,
        'quizTitle': _quiz!.title,
        'answers': _answers,
        'score': score,
        'passed': passed,
        'createdAt': FieldValue.serverTimestamp(),
      });
      
      setState(() {
        _result = QuizResult(
          score: score,
          passed: passed,
          correctCount: correctCount,
          total: _quiz!.questions.length,
          details: details,
        );
        _attemptsCount++;
      });
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Erreur: $e')),
        );
      }
    }
  }
}

class QuizResult {
  final int score;
  final bool passed;
  final int correctCount;
  final int total;
  final List<QuestionResult> details;

  QuizResult({
    required this.score,
    required this.passed,
    required this.correctCount,
    required this.total,
    required this.details,
  });
}

class QuestionResult {
  final String questionId;
  final int? selectedIndex;
  final int correctAnswerIndex;
  final bool isCorrect;
  final String explanation;

  QuestionResult({
    required this.questionId,
    required this.selectedIndex,
    required this.correctAnswerIndex,
    required this.isCorrect,
    required this.explanation,
  });
}

