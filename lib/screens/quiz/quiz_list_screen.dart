import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:go_router/go_router.dart';
import '../../providers/quiz_provider.dart';
import '../../providers/purchase_provider.dart';
import '../../providers/auth_provider.dart';
import '../../widgets/loading_widget.dart';
import '../../widgets/empty_state_widget.dart';

class QuizListScreen extends StatefulWidget {
  final String courseId;

  const QuizListScreen({super.key, required this.courseId});

  @override
  State<QuizListScreen> createState() => _QuizListScreenState();
}

class _QuizListScreenState extends State<QuizListScreen> {
  final PurchaseProvider _purchaseProvider = PurchaseProvider();
  bool _owns = false;
  bool _isLoading = true;

  @override
  void initState() {
    super.initState();
    _checkOwnership();
    context.read<QuizProvider>().listenToQuizzes(widget.courseId);
  }

  Future<void> _checkOwnership() async {
    final user = context.read<AuthProvider>().user;
    if (user == null) {
      context.go('/');
      return;
    }

    final hasAccess =
        await _purchaseProvider.userOwnsCourse(user.uid, widget.courseId);
    setState(() {
      _owns = hasAccess;
      _isLoading = false;
    });
  }

  @override
  Widget build(BuildContext context) {
    if (_isLoading) {
      return const Scaffold(
        body: LoadingWidget(message: 'Chargement...'),
      );
    }

    final quizProvider = context.watch<QuizProvider>();

    return Scaffold(
      appBar: AppBar(
        title: const Text('Quizzes du cours'),
      ),
      body: Column(
        children: [
          // Warning if not owned
          if (!_owns)
            Container(
              width: double.infinity,
              padding: const EdgeInsets.all(16),
              color: Colors.orange[100],
              child: Row(
                children: [
                  const Icon(Icons.warning, color: Colors.orange),
                  const SizedBox(width: 12),
                  const Expanded(
                    child: Text(
                      '⚠️ Vous devez acheter ce cours pour accéder aux quizzes.',
                    ),
                  ),
                  ElevatedButton(
                    onPressed: () =>
                        context.push('/payment?courseId=${widget.courseId}'),
                    child: const Text('🛒 Acheter'),
                  ),
                ],
              ),
            ),

          // Info
          Padding(
            padding: const EdgeInsets.all(16),
            child: Text(
              '${quizProvider.quizzes.length} quiz${quizProvider.quizzes.length > 1 ? 's' : ''} disponible${quizProvider.quizzes.length > 1 ? 's' : ''}',
              style: TextStyle(color: Colors.grey[600]),
            ),
          ),

          // List
          Expanded(
            child: quizProvider.quizzes.isEmpty
                ? const EmptyStateWidget(
                    icon: Icons.quiz_outlined,
                    message: 'Aucun quiz disponible',
                  )
                : ListView.builder(
                    padding: const EdgeInsets.all(16),
                    itemCount: quizProvider.quizzes.length,
                    itemBuilder: (context, index) {
                      final quiz = quizProvider.quizzes[index];

                      return Card(
                        margin: const EdgeInsets.only(bottom: 12),
                        child: ListTile(
                          leading: Icon(
                            Icons.quiz,
                            color: _owns
                                ? const Color(0xFFF59E0B)
                                : Colors.grey,
                            size: 32,
                          ),
                          title: Row(
                            children: [
                              Expanded(
                                child: Text(
                                  quiz.title,
                                  style: const TextStyle(
                                    fontWeight: FontWeight.bold,
                                  ),
                                ),
                              ),
                              if (!_owns)
                                const Icon(Icons.lock, color: Colors.red, size: 20),
                            ],
                          ),
                          subtitle: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(quiz.description),
                              const SizedBox(height: 4),
                              Text(
                                '${quiz.questions.length} questions • '
                                'Score: ${quiz.passScore}% • '
                                'Max: ${quiz.maxAttempts ?? '∞'}',
                                style: TextStyle(
                                  fontSize: 12,
                                  color: Colors.grey[600],
                                ),
                              ),
                            ],
                          ),
                          trailing: _owns
                              ? ElevatedButton(
                                  onPressed: () => context.push('/quiz/${quiz.id}'),
                                  child: const Text('🎯 Commencer'),
                                )
                              : ElevatedButton(
                                  onPressed: () => context.push(
                                      '/payment?courseId=${widget.courseId}'),
                                  child: const Text('🛒 Acheter'),
                                ),
                        ),
                      );
                    },
                  ),
          ),
        ],
      ),
    );
  }
}