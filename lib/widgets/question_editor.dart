// widgets/question_editor.dart
import 'package:flutter/material.dart';
import '../models/quiz_model.dart';
import '../models/quiz_question_model.dart';

class QuestionEditor extends StatefulWidget {
  final QuizQuestion question;
  final int questionNumber;
  final Function(QuizQuestion) onChanged;
  final VoidCallback onRemove;

  const QuestionEditor({
    super.key,
    required this.question,
    required this.questionNumber,
    required this.onChanged,
    required this.onRemove,
  });

  @override
  State<QuestionEditor> createState() => _QuestionEditorState();
}

class _QuestionEditorState extends State<QuestionEditor> {
  late TextEditingController _textController;
  late TextEditingController _explanationController;
  late List<TextEditingController> _choiceControllers;
  late int _correctAnswerIndex;

  @override
  void initState() {
    super.initState();
    _textController = TextEditingController(text: widget.question.text);
    _explanationController = TextEditingController(text: widget.question.explanation);
    _correctAnswerIndex = widget.question.correctAnswerIndex;
    _choiceControllers = widget.question.choices
        .map((choice) => TextEditingController(text: choice))
        .toList();
  }

  @override
  void dispose() {
    _textController.dispose();
    _explanationController.dispose();
    for (var controller in _choiceControllers) {
      controller.dispose();
    }
    super.dispose();
  }

  void _notifyChange() {
    final updatedQuestion = QuizQuestion(
      id: widget.question.id,
      text: _textController.text,
      choices: _choiceControllers.map((c) => c.text).toList(),
      correctAnswerIndex: _correctAnswerIndex,
      explanation: _explanationController.text,
    );
    widget.onChanged(updatedQuestion);
  }

  void _addChoice() {
    setState(() {
      _choiceControllers.add(TextEditingController());
      _notifyChange();
    });
  }

  void _removeChoice(int index) {
    if (_choiceControllers.length <= 2) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Au moins 2 choix requis')),
      );
      return;
    }

    setState(() {
      _choiceControllers[index].dispose();
      _choiceControllers.removeAt(index);
      
      // Adjust correct answer index if needed
      if (_correctAnswerIndex >= _choiceControllers.length) {
        _correctAnswerIndex = 0;
      }
      _notifyChange();
    });
  }

  @override
  Widget build(BuildContext context) {
    return Card(
      margin: const EdgeInsets.only(bottom: 16),
      elevation: 2,
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Header
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Text(
                  'Question ${widget.questionNumber}',
                  style: Theme.of(context).textTheme.titleMedium?.copyWith(
                        fontWeight: FontWeight.bold,
                      ),
                ),
                IconButton(
                  icon: const Icon(Icons.delete, color: Colors.red),
                  onPressed: widget.onRemove,
                ),
              ],
            ),
            const SizedBox(height: 16),

            // Question text
            TextFormField(
              controller: _textController,
              decoration: const InputDecoration(
                labelText: 'Texte de la question',
                border: OutlineInputBorder(),
              ),
              maxLines: 2,
              onChanged: (_) => _notifyChange(),
              validator: (value) =>
                  value?.isEmpty ?? true ? 'Requis' : null,
            ),
            const SizedBox(height: 16),

            // Choices
            Text(
              'Choix de réponses',
              style: Theme.of(context).textTheme.titleSmall,
            ),
            const SizedBox(height: 8),

            ..._choiceControllers.asMap().entries.map((entry) {
              final index = entry.key;
              final controller = entry.value;
              return Padding(
                padding: const EdgeInsets.only(bottom: 8),
                child: Row(
                  children: [
                    Radio<int>(
                      value: index,
                      groupValue: _correctAnswerIndex,
                      onChanged: (value) {
                        setState(() {
                          _correctAnswerIndex = value!;
                          _notifyChange();
                        });
                      },
                    ),
                    Expanded(
                      child: TextFormField(
                        controller: controller,
                        decoration: InputDecoration(
                          labelText: 'Choix ${index + 1}',
                          border: const OutlineInputBorder(),
                        ),
                        onChanged: (_) => _notifyChange(),
                        validator: (value) =>
                            value?.isEmpty ?? true ? 'Requis' : null,
                      ),
                    ),
                    if (_choiceControllers.length > 2)
                      IconButton(
                        icon: const Icon(Icons.remove_circle, color: Colors.red),
                        onPressed: () => _removeChoice(index),
                      ),
                  ],
                ),
              );
            }),

            // Add choice button
            TextButton.icon(
              onPressed: _addChoice,
              icon: const Icon(Icons.add),
              label: const Text('Ajouter un choix'),
            ),

            const SizedBox(height: 16),

            // Explanation
            TextFormField(
              controller: _explanationController,
              decoration: const InputDecoration(
                labelText: 'Explication (optionnel)',
                border: OutlineInputBorder(),
                prefixIcon: Icon(Icons.lightbulb_outline),
              ),
              maxLines: 2,
              onChanged: (_) => _notifyChange(),
            ),
          ],
        ),
      ),
    );
  }
}