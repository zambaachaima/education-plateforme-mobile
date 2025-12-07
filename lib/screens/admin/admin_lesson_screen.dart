// screens/admin/admin_quiz_screen.dart
import 'package:flutter/material.dart';
import 'package:lms_flutter/models/question_model.dart';
import 'package:provider/provider.dart';
import 'package:uuid/uuid.dart';
import '../../providers/quiz_provider.dart';
import '../../models/quiz_model.dart';
import '../../widgets/question_editor.dart';
import '../../models/quiz_question_model.dart';

class AdminQuizScreen extends StatefulWidget {
  final String courseId;

  const AdminQuizScreen({super.key, required this.courseId});

  @override
  State<AdminQuizScreen> createState() => _AdminQuizScreenState();
}

class _AdminQuizScreenState extends State<AdminQuizScreen> {
  final _formKey = GlobalKey<FormState>();
  final _titleController = TextEditingController();
  final _descriptionController = TextEditingController();
  final _passScoreController = TextEditingController(text: '70');
  final _maxAttemptsController = TextEditingController(text: '3');
  
  List<QuizQuestion> _questions = [];
  Quiz? _editingQuiz;
  bool _showForm = false;
  bool _isLoading = false;
  Quiz? _previewQuiz;
  String _searchQuery = '';

  @override
  void initState() {
    super.initState();
    context.read<QuizProvider>().listenToQuizzes(widget.courseId);
  }

  @override
  Widget build(BuildContext context) {
    final quizProvider = context.watch<QuizProvider>();
    
    final filteredQuizzes = quizProvider.quizzes
        .where((q) => q.title.toLowerCase().contains(_searchQuery.toLowerCase()))
        .toList();

    return Scaffold(
      appBar: AppBar(
        title: const Text('Gestion des quizzes'),
        actions: [
          IconButton(
            icon: const Icon(Icons.add),
            onPressed: _startNew,
          ),
        ],
      ),
      body: Stack(
        children: [
          Column(
            children: [
              // Search
              Padding(
                padding: const EdgeInsets.all(16),
                child: TextField(
                  decoration: InputDecoration(
                    hintText: 'Rechercher un quiz...',
                    prefixIcon: const Icon(Icons.search),
                    border: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(10),
                    ),
                  ),
                  onChanged: (value) => setState(() => _searchQuery = value),
                ),
              ),

              // Info
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: 16),
                child: Text(
                  'Ce cours contient ${quizProvider.quizzes.length} quiz${quizProvider.quizzes.length > 1 ? 's' : ''}',
                  style: TextStyle(color: Colors.grey[600]),
                ),
              ),

              const SizedBox(height: 16),

              // Form
              if (_showForm) ...[
                Expanded(
                  child: SingleChildScrollView(
                    padding: const EdgeInsets.all(16),
                    child: Card(
                      child: Padding(
                        padding: const EdgeInsets.all(16),
                        child: Form(
                          key: _formKey,
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                _editingQuiz?.id == null
                                    ? 'Nouveau quiz'
                                    : 'Modifier le quiz',
                                style: Theme.of(context).textTheme.titleLarge,
                              ),
                              const SizedBox(height: 16),
                              
                              TextFormField(
                                controller: _titleController,
                                decoration: const InputDecoration(
                                  labelText: 'Titre du quiz',
                                  prefixIcon: Icon(Icons.title),
                                ),
                                validator: (value) =>
                                    value?.isEmpty ?? true ? 'Requis' : null,
                              ),
                              const SizedBox(height: 16),
                              
                              TextFormField(
                                controller: _descriptionController,
                                decoration: const InputDecoration(
                                  labelText: 'Description',
                                  prefixIcon: Icon(Icons.description),
                                ),
                                maxLines: 2,
                              ),
                              const SizedBox(height: 16),
                              
                              Row(
                                children: [
                                  Expanded(
                                    child: TextFormField(
                                      controller: _passScoreController,
                                      decoration: const InputDecoration(
                                        labelText: 'Score de passage (%)',
                                        prefixIcon: Icon(Icons.percent),
                                      ),
                                      keyboardType: TextInputType.number,
                                      validator: (value) {
                                        if (value?.isEmpty ?? true) return 'Requis';
                                        final num = int.tryParse(value!);
                                        if (num == null || num < 0 || num > 100) {
                                          return 'Entre 0 et 100';
                                        }
                                        return null;
                                      },
                                    ),
                                  ),
                                  const SizedBox(width: 16),
                                  Expanded(
                                    child: TextFormField(
                                      controller: _maxAttemptsController,
                                      decoration: const InputDecoration(
                                        labelText: 'Tentatives max',
                                        prefixIcon: Icon(Icons.repeat),
                                      ),
                                      keyboardType: TextInputType.number,
                                      validator: (value) {
                                        if (value?.isEmpty ?? true) return 'Requis';
                                        final num = int.tryParse(value!);
                                        if (num == null || num < 0) {
                                          return 'Nombre positif';
                                        }
                                        return null;
                                      },
                                    ),
                                  ),
                                ],
                              ),
                              
                              const SizedBox(height: 24),
                              const Divider(),
                              
                              Row(
                                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                                children: [
                                  Text(
                                    'Questions (${_questions.length})',
                                    style: Theme.of(context).textTheme.titleMedium,
                                  ),
                                  ElevatedButton.icon(
                                    onPressed: _addQuestion,
                                    icon: const Icon(Icons.add),
                                    label: const Text('Ajouter'),
                                  ),
                                ],
                              ),
                              
                              const SizedBox(height: 16),
                              
                              ..._questions.asMap().entries.map((entry) {
                                final index = entry.key;
                                final question = entry.value;
                                return QuestionEditor(
                                  key: ValueKey(question.id),
                                  question: question,
                                  questionNumber: index + 1,
                                  onChanged: (updated) {
                                    setState(() {
                                      _questions[index] = updated;
                                    });
                                  },
                                  onRemove: () => _removeQuestion(index),
                                );
                              }),
                              
                              const SizedBox(height: 24),
                              
                              if (_isLoading)
                                const Center(child: CircularProgressIndicator())
                              else
                                Row(
                                  children: [
                                    Expanded(
                                      child: ElevatedButton(
                                        onPressed: _handleSubmit,
                                        child: Text(
                                          _editingQuiz?.id == null
                                              ? '➕ Créer'
                                              : '💾 Sauvegarder',
                                        ),
                                      ),
                                    ),
                                    const SizedBox(width: 8),
                                    Expanded(
                                      child: OutlinedButton(
                                        onPressed: _resetForm,
                                        child: const Text('❌ Annuler'),
                                      ),
                                    ),
                                  ],
                                ),
                            ],
                          ),
                        ),
                      ),
                    ),
                  ),
                ),
              ] else ...[
                // List
                Expanded(
                  child: ListView.builder(
                    padding: const EdgeInsets.all(16),
                    itemCount: filteredQuizzes.length,
                    itemBuilder: (context, index) {
                      final quiz = filteredQuizzes[index];
                      return Card(
                        margin: const EdgeInsets.only(bottom: 12),
                        child: ListTile(
                          leading: const Icon(
                            Icons.quiz,
                            color: Color(0xFFF59E0B),
                            size: 32,
                          ),
                          title: Text(
                            quiz.title,
                            style: const TextStyle(fontWeight: FontWeight.bold),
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
                          trailing: PopupMenuButton(
                            itemBuilder: (context) => [
                              const PopupMenuItem(
                                value: 'edit',
                                child: Row(
                                  children: [
                                    Icon(Icons.edit),
                                    SizedBox(width: 8),
                                    Text('Modifier'),
                                  ],
                                ),
                              ),
                              const PopupMenuItem(
                                value: 'preview',
                                child: Row(
                                  children: [
                                    Icon(Icons.visibility),
                                    SizedBox(width: 8),
                                    Text('Aperçu'),
                                  ],
                                ),
                              ),
                              const PopupMenuItem(
                                value: 'delete',
                                child: Row(
                                  children: [
                                    Icon(Icons.delete, color: Colors.red),
                                    SizedBox(width: 8),
                                    Text(
                                      'Supprimer',
                                      style: TextStyle(color: Colors.red),
                                    ),
                                  ],
                                ),
                              ),
                            ],
                            onSelected: (value) {
                              if (value == 'edit') {
                                _handleEdit(quiz);
                              } else if (value == 'preview') {
                                setState(() => _previewQuiz = quiz);
                              } else if (value == 'delete') {
                                _handleDelete(quiz);
                              }
                            },
                          ),
                        ),
                      );
                    },
                  ),
                ),
              ],
            ],
          ),

          // Preview Modal
          if (_previewQuiz != null)
            Positioned.fill(
              child: Container(
                color: Colors.black54,
                child: Center(
                  child: Container(
                    margin: const EdgeInsets.all(24),
                    padding: const EdgeInsets.all(24),
                    decoration: BoxDecoration(
                      color: Colors.white,
                      borderRadius: BorderRadius.circular(20),
                    ),
                    child: SingleChildScrollView(
                      child: Column(
                        mainAxisSize: MainAxisSize.min,
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Row(
                            mainAxisAlignment: MainAxisAlignment.spaceBetween,
                            children: [
                              Expanded(
                                child: Text(
                                  '${_previewQuiz!.title} — Aperçu',
                                  style: Theme.of(context).textTheme.titleLarge,
                                ),
                              ),
                              IconButton(
                                icon: const Icon(Icons.close),
                                onPressed: () => setState(() => _previewQuiz = null),
                              ),
                            ],
                          ),
                          const SizedBox(height: 8),
                          Text(_previewQuiz!.description),
                          const SizedBox(height: 16),
                          const Divider(),
                          ..._previewQuiz!.questions.asMap().entries.map((entry) {
                            final index = entry.key;
                            final q = entry.value;
                            return Padding(
                              padding: const EdgeInsets.symmetric(vertical: 12),
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Text(
                                    'Q${index + 1}. ${q.text}',
                                    style: const TextStyle(fontWeight: FontWeight.bold),
                                  ),
                                  const SizedBox(height: 8),
                                  ...q.choices.asMap().entries.map((choiceEntry) {
                                    final choiceIndex = choiceEntry.key;
                                    final choice = choiceEntry.value;
                                    final isCorrect = choiceIndex == q.correctAnswerIndex;
                                    return Padding(
                                      padding: const EdgeInsets.symmetric(vertical: 4),
                                      child: Row(
                                        children: [
                                          Icon(
                                            isCorrect
                                                ? Icons.check_circle
                                                : Icons.radio_button_unchecked,
                                            color: isCorrect ? Colors.green : Colors.grey,
                                            size: 20,
                                          ),
                                          const SizedBox(width: 8),
                                          Expanded(
                                            child: Text(
                                              choice,
                                              style: TextStyle(
                                                fontWeight: isCorrect
                                                    ? FontWeight.bold
                                                    : FontWeight.normal,
                                                color: isCorrect
                                                    ? Colors.green
                                                    : Colors.black,
                                              ),
                                            ),
                                          ),
                                        ],
                                      ),
                                    );
                                  }),
                                  if (q.explanation.isNotEmpty) ...[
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
                                              q.explanation,
                                              style: const TextStyle(
                                                fontStyle: FontStyle.italic,
                                              ),
                                            ),
                                          ),
                                        ],
                                      ),
                                    ),
                                  ],
                                ],
                              ),
                            );
                          }),
                        ],
                      ),
                    ),
                  ),
                ),
              ),
            ),
        ],
      ),
    );
  }

  void _startNew() {
    setState(() {
      _editingQuiz = null;
      _titleController.clear();
      _descriptionController.clear();
      _passScoreController.text = '70';
      _maxAttemptsController.text = '3';
      _questions = [_createEmptyQuestion()];
      _showForm = true;
    });
  }

  void _resetForm() {
    setState(() {
      _editingQuiz = null;
      _showForm = false;
      _questions = [];
    });
  }

  void _handleEdit(Quiz quiz) {
    setState(() {
      _editingQuiz = quiz;
      _titleController.text = quiz.title;
      _descriptionController.text = quiz.description;
      _passScoreController.text = quiz.passScore.toString();
      _maxAttemptsController.text = (quiz.maxAttempts ?? 3).toString();
      _questions = List.from(quiz.questions);
      _showForm = true;
    });
  }

  QuizQuestion _createEmptyQuestion() {
    return QuizQuestion(
      id: const Uuid().v4(),
      text: '',
      choices: ['', '', ''],
      correctAnswerIndex: 0,
      explanation: '',
    );
  }

  void _addQuestion() {
    setState(() {
      _questions.add(_createEmptyQuestion());
    });
  }

  void _removeQuestion(int index) {
    setState(() {
      _questions.removeAt(index);
    });
  }

  Future<void> _handleSubmit() async {
    if (!_formKey.currentState!.validate()) return;
    
    if (_questions.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Ajoutez au moins une question')),
      );
      return;
    }

    setState(() => _isLoading = true);

    try {
      final quiz = Quiz(
        id: _editingQuiz?.id ?? '',
        courseId: widget.courseId,
        title: _titleController.text,
        description: _descriptionController.text,
        questions: _questions.map((q) => Question(
          id: q.id,
          text: q.text,
          choices: q.choices,
          correctAnswerIndex: q.correctAnswerIndex,
          explanation: q.explanation,
        )).toList(),
        passScore: int.parse(_passScoreController.text),
        maxAttempts: int.tryParse(_maxAttemptsController.text),
      );

      final quizProvider = context.read<QuizProvider>();

      if (_editingQuiz?.id == null) {
        await quizProvider.addQuiz(quiz);
        if (mounted) {
          ScaffoldMessenger.of(context).showSnackBar(
            const SnackBar(content: Text('Quiz ajouté !')),
          );
        }
      } else {
        await quizProvider.updateQuiz(_editingQuiz!.id ?? '', quiz);
        if (mounted) {
          ScaffoldMessenger.of(context).showSnackBar(
            const SnackBar(content: Text('Quiz mis à jour !')),
          );
        }
      }

      _resetForm();
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Erreur: $e')),
        );
      }
    } finally {
      setState(() => _isLoading = false);
    }
  }

  Future<void> _handleDelete(Quiz quiz) async {
    final confirm = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Supprimer le quiz'),
        content: Text('Voulez-vous vraiment supprimer "${quiz.title}" ?'),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context, false),
            child: const Text('Annuler'),
          ),
          ElevatedButton(
            onPressed: () => Navigator.pop(context, true),
            style: ElevatedButton.styleFrom(backgroundColor: Colors.red),
            child: const Text('Supprimer'),
          ),
        ],
      ),
    );

    if (confirm == true && mounted) {
      try {
        await context.read<QuizProvider>().deleteQuiz(quiz.id!);
        if (mounted) {
          ScaffoldMessenger.of(context).showSnackBar(
            const SnackBar(content: Text('Quiz supprimé !')),
          );
        }
      } catch (e) {
        if (mounted) {
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(content: Text('Erreur: $e')),
          );
        }
      }
    }
  }

  @override
  void dispose() {
    _titleController.dispose();
    _descriptionController.dispose();
    _passScoreController.dispose();
    _maxAttemptsController.dispose();
    super.dispose();
  }
}