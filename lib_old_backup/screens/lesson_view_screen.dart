import 'package:flutter/material.dart';
import 'package:flutter_markdown/flutter_markdown.dart';
import 'package:uuid/uuid.dart';
import '../models/lesson_pack.dart';
import '../models/progress_event.dart';
import '../services/local_db_service.dart';
import 'quiz_screen.dart';

/// PRD 5.2 steps 3-4: lesson content renders from local storage;
/// every meaningful action gets queued as a sync event in the outbox.
class LessonViewScreen extends StatefulWidget {
  final Lesson lesson;
  const LessonViewScreen({super.key, required this.lesson});

  @override
  State<LessonViewScreen> createState() => _LessonViewScreenState();
}

class _LessonViewScreenState extends State<LessonViewScreen> {
  final _uuid = const Uuid();

  @override
  void initState() {
    super.initState();
    _logEvent(ProgressEventType.lessonOpened, {});
  }

  void _logEvent(ProgressEventType type, Map<String, dynamic> payload) {
    final student = LocalDbService.activeStudent;
    if (student == null) return;
    LocalDbService.enqueueEvent(ProgressEvent(
      id: _uuid.v4(),
      studentId: student.id,
      type: type,
      payload: {'lessonId': widget.lesson.id, ...payload},
      createdAt: DateTime.now(),
    ));
  }

  Future<void> _markComplete() async {
    final student = LocalDbService.activeStudent;
    if (student == null) return;
    await LocalDbService.markLessonCompleted(student.id, widget.lesson.id);
    _logEvent(ProgressEventType.lessonCompleted, {});
    if (!mounted) return;
    ScaffoldMessenger.of(context)
        .showSnackBar(const SnackBar(content: Text('Lesson marked complete')));
    Navigator.of(context).pop();
  }

  @override
  Widget build(BuildContext context) {
    final hasQuiz = widget.lesson.quiz != null;
    return Scaffold(
      appBar: AppBar(title: Text(widget.lesson.title)),
      body: Markdown(data: widget.lesson.contentMarkdown),
      bottomNavigationBar: SafeArea(
        child: Padding(
          padding: const EdgeInsets.all(12),
          child: Row(
            children: [
              Expanded(
                child: OutlinedButton(
                  onPressed: _markComplete,
                  child: const Text('Mark complete'),
                ),
              ),
              if (hasQuiz) ...[
                const SizedBox(width: 12),
                Expanded(
                  child: FilledButton(
                    onPressed: () async {
                      await Navigator.of(context).push(MaterialPageRoute(
                          builder: (_) =>
                              QuizScreen(lesson: widget.lesson)));
                      if (mounted) setState(() {});
                    },
                    child: const Text('Take quiz'),
                  ),
                ),
              ],
            ],
          ),
        ),
      ),
    );
  }
}
