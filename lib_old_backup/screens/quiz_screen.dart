import 'package:flutter/material.dart';
import 'package:uuid/uuid.dart';
import '../models/lesson_pack.dart';
import '../models/progress_event.dart';
import '../services/local_db_service.dart';

/// PRD 5.2 step 5: "Quiz is graded locally (MCQ, true/false, fill-in-blank
/// with exact/fuzzy match). Result stored locally with timestamp."
class QuizScreen extends StatefulWidget {
  final Lesson lesson;
  const QuizScreen({super.key, required this.lesson});

  @override
  State<QuizScreen> createState() => _QuizScreenState();
}

class _QuizScreenState extends State<QuizScreen> {
  final Map<String, String> _answers = {}; // questionId -> chosen/typed answer
  bool _submitted = false;
  double? _score;

  @override
  Widget build(BuildContext context) {
    final quiz = widget.lesson.quiz!;
    return Scaffold(
      appBar: AppBar(title: const Text('Quiz')),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          for (final q in quiz.questions) _buildQuestion(q),
          const SizedBox(height: 16),
          if (!_submitted)
            FilledButton(
              onPressed: _allAnswered(quiz) ? _submit : null,
              child: const Text('Submit quiz'),
            )
          else
            _ResultBanner(score: _score!, onDone: () => Navigator.of(context).pop()),
        ],
      ),
    );
  }

  bool _allAnswered(Quiz quiz) =>
      quiz.questions.every((q) => (_answers[q.id] ?? '').trim().isNotEmpty);

  Widget _buildQuestion(Question q) {
    Widget input;
    switch (q.type) {
      case QuestionType.mcq:
        input = Column(
          children: q.options
              .map((opt) => RadioListTile<String>(
                    title: Text(opt),
                    value: opt,
                    groupValue: _answers[q.id],
                    onChanged: _submitted
                        ? null
                        : (v) => setState(() => _answers[q.id] = v!),
                  ))
              .toList(),
        );
        break;
      case QuestionType.trueFalse:
        input = Row(
          children: [
            Expanded(
              child: RadioListTile<String>(
                title: const Text('True'),
                value: 'true',
                groupValue: _answers[q.id],
                onChanged: _submitted
                    ? null
                    : (v) => setState(() => _answers[q.id] = v!),
              ),
            ),
            Expanded(
              child: RadioListTile<String>(
                title: const Text('False'),
                value: 'false',
                groupValue: _answers[q.id],
                onChanged: _submitted
                    ? null
                    : (v) => setState(() => _answers[q.id] = v!),
              ),
            ),
          ],
        );
        break;
      case QuestionType.fillBlank:
        input = TextField(
          enabled: !_submitted,
          decoration: const InputDecoration(hintText: 'Your answer'),
          onChanged: (v) => _answers[q.id] = v,
        );
        break;
    }

    final correct = _submitted && _isCorrect(q);
    return Card(
      color: _submitted
          ? (correct ? Colors.green.shade50 : Colors.red.shade50)
          : null,
      child: Padding(
        padding: const EdgeInsets.all(12),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(q.text, style: const TextStyle(fontWeight: FontWeight.bold)),
            input,
            if (_submitted && !correct)
              Padding(
                padding: const EdgeInsets.only(top: 4),
                child: Text('Correct answer: ${q.correctAnswer}',
                    style: const TextStyle(color: Colors.red, fontSize: 12)),
              ),
          ],
        ),
      ),
    );
  }

  /// Exact match for MCQ/true-false; simple case-insensitive, trimmed
  /// "fuzzy" match for fill-in-blank per PRD 5.2 step 5.
  bool _isCorrect(Question q) {
    final given = (_answers[q.id] ?? '').trim().toLowerCase();
    final correct = q.correctAnswer.trim().toLowerCase();
    return given == correct;
  }

  Future<void> _submit() async {
    final quiz = widget.lesson.quiz!;
    final correctCount = quiz.questions.where(_isCorrect).length;
    final score = correctCount / quiz.questions.length;

    final student = LocalDbService.activeStudent;
    if (student != null) {
      await LocalDbService.saveQuizScore(student.id, widget.lesson.id, score);
      await LocalDbService.enqueueEvent(ProgressEvent(
        id: const Uuid().v4(),
        studentId: student.id,
        type: ProgressEventType.quizSubmitted,
        payload: {
          'lessonId': widget.lesson.id,
          'quizId': quiz.id,
          'score': score,
          'answers': _answers,
        },
        createdAt: DateTime.now(),
      ));
    }

    setState(() {
      _submitted = true;
      _score = score;
    });
  }
}

class _ResultBanner extends StatelessWidget {
  final double score;
  final VoidCallback onDone;
  const _ResultBanner({required this.score, required this.onDone});

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        Text('Score: ${(score * 100).toStringAsFixed(0)}%',
            style: const TextStyle(fontSize: 20, fontWeight: FontWeight.bold)),
        const SizedBox(height: 8),
        FilledButton(onPressed: onDone, child: const Text('Back to lesson')),
      ],
    );
  }
}
