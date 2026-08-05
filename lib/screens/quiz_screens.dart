import 'package:flutter/material.dart';
import '../models.dart';
import '../services/storage_service.dart';
import '../theme/app_theme.dart';

class QuizScreen extends StatefulWidget {
  final Quiz quiz;
  final String lessonId;
  final String studentId;
  const QuizScreen({super.key, required this.quiz, required this.lessonId, required this.studentId});
  @override
  State<QuizScreen> createState() => _QuizScreenState();
}

class _QuizScreenState extends State<QuizScreen> {
  final Map<String, String> answers = {};
  final Map<String, TextEditingController> blankCtrls = {};

  @override
  void dispose() {
    for (final c in blankCtrls.values) {
      c.dispose();
    }
    super.dispose();
  }

  bool _isCorrect(Question q, String given) {
    // Fill-blank uses a loose, case-insensitive / whitespace-trimmed
    // match per PRD 5.2 ("exact/fuzzy match").
    return given.trim().toLowerCase() == q.correctAnswer.trim().toLowerCase();
  }

  Future<void> _submit() async {
    int correct = 0;
    for (final q in widget.quiz.questions) {
      final given = q.type == QuestionType.fillBlank
          ? (blankCtrls[q.id]?.text ?? '')
          : (answers[q.id] ?? '');
      if (_isCorrect(q, given)) correct++;
    }
    final score = correct / widget.quiz.questions.length;
    await StorageService.instance.saveQuizScore(widget.studentId, widget.quiz.id, score);
    await StorageService.instance.addProgressEvent(ProgressEvent(
      id: newId(),
      studentId: widget.studentId,
      type: ProgressType.quizSubmitted,
      lessonId: widget.lessonId,
      quizId: widget.quiz.id,
      score: score,
      createdAt: DateTime.now(),
    ));
    if (!mounted) return;
    Navigator.of(context).pushReplacement(
        MaterialPageRoute(builder: (_) => QuizResultScreen(score: score, total: widget.quiz.questions.length, correct: correct)));
  }

  Widget _questionCard(Question q, int index) {
    return Container(
      margin: const EdgeInsets.only(bottom: 14),
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: AppColors.bgLight,
        border: Border.all(color: AppColors.border),
        borderRadius: BorderRadius.circular(kCardRadius),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text('Question ${index + 1} of ${widget.quiz.questions.length}',
              style: const TextStyle(fontSize: 11, color: AppColors.textSecondary)),
          const SizedBox(height: 6),
          Text(q.text, style: const TextStyle(fontSize: 15, fontWeight: FontWeight.w600)),
          const SizedBox(height: 12),
          if (q.type == QuestionType.mcq || q.type == QuestionType.trueFalse)
            ...q.options.map((opt) {
              final selected = answers[q.id] == opt;
              return Padding(
                padding: const EdgeInsets.only(bottom: 8),
                child: InkWell(
                  borderRadius: BorderRadius.circular(100),
                  onTap: () => setState(() => answers[q.id] = opt),
                  child: AnimatedContainer(
                    duration: const Duration(milliseconds: 150),
                    padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
                    decoration: BoxDecoration(
                      color: selected ? AppColors.purple900 : Colors.white,
                      border: Border.all(color: selected ? AppColors.purple900 : AppColors.border),
                      borderRadius: BorderRadius.circular(100),
                    ),
                    child: Text(opt,
                        style: TextStyle(color: selected ? Colors.white : AppColors.textPrimary, fontSize: 14)),
                  ),
                ),
              );
            })
          else
            TextField(
              controller: blankCtrls.putIfAbsent(q.id, () => TextEditingController()),
              decoration: const InputDecoration(hintText: 'Type your answer'),
            ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Quiz')),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(20),
        child: Column(
          children: [
            for (int i = 0; i < widget.quiz.questions.length; i++)
              _questionCard(widget.quiz.questions[i], i),
            const SizedBox(height: 8),
            ElevatedButton(onPressed: _submit, child: const Text('Submit quiz')),
          ],
        ),
      ),
    );
  }
}

class QuizResultScreen extends StatelessWidget {
  final double score;
  final int total;
  final int correct;
  const QuizResultScreen({super.key, required this.score, required this.total, required this.correct});

  @override
  Widget build(BuildContext context) {
    final pct = (score * 100).round();
    final passed = score >= 0.7;
    return Scaffold(
      body: SafeArea(
        child: Padding(
          padding: const EdgeInsets.all(24),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              TweenAnimationBuilder<double>(
                tween: Tween(begin: 0, end: score),
                duration: const Duration(milliseconds: 800),
                curve: Curves.easeOutCubic,
                builder: (context, value, _) => SizedBox(
                  height: 140,
                  width: 140,
                  child: Stack(
                    alignment: Alignment.center,
                    children: [
                      CircularProgressIndicator(
                        value: value,
                        strokeWidth: 10,
                        backgroundColor: AppColors.purple50,
                        valueColor: AlwaysStoppedAnimation(passed ? AppColors.green400 : AppColors.coral400),
                      ),
                      Text('${(value * 100).round()}%',
                          style: const TextStyle(fontSize: 26, fontWeight: FontWeight.w600)),
                    ],
                  ),
                ),
              ),
              const SizedBox(height: 20),
              Text(passed ? 'Nicely done!' : 'Keep practicing',
                  style: Theme.of(context).textTheme.titleLarge),
              const SizedBox(height: 6),
              Text('You got $correct out of $total correct ($pct%)',
                  style: const TextStyle(color: AppColors.textSecondary)),
              const SizedBox(height: 6),
              const Text('Saved locally — will sync automatically when you\'re online.',
                  style: TextStyle(fontSize: 12, color: AppColors.textMuted), textAlign: TextAlign.center),
              const SizedBox(height: 28),
              ElevatedButton(
                onPressed: () => Navigator.of(context)..pop()..pop(),
                child: const Text('Back to lessons'),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
