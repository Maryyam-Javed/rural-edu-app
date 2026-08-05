import 'package:flutter/material.dart';
import 'package:flutter_markdown/flutter_markdown.dart';
import '../models.dart';
import '../services/storage_service.dart';
import '../theme/app_theme.dart';
import 'quiz_screens.dart';

class LessonListScreen extends StatefulWidget {
  final LessonPack pack;
  final String studentId;
  const LessonListScreen({super.key, required this.pack, required this.studentId});
  @override
  State<LessonListScreen> createState() => _LessonListScreenState();
}

class _LessonListScreenState extends State<LessonListScreen> {
  @override
  Widget build(BuildContext context) {
    final lessons = [...widget.pack.lessons]..sort((a, b) => a.order.compareTo(b.order));
    return Scaffold(
      appBar: AppBar(title: Text(widget.pack.title)),
      body: ListView.separated(
        padding: const EdgeInsets.all(20),
        itemCount: lessons.length,
        separatorBuilder: (_, __) => const SizedBox(height: 10),
        itemBuilder: (context, i) {
          final lesson = lessons[i];
          final completed = StorageService.instance.isLessonCompleted(widget.studentId, lesson.id);
          final unlocked = i == 0 ||
              StorageService.instance.isLessonCompleted(widget.studentId, lessons[i - 1].id);
          return Opacity(
            opacity: unlocked ? 1 : 0.5,
            child: Container(
              padding: const EdgeInsets.all(14),
              decoration: BoxDecoration(
                color: completed ? AppColors.green50 : AppColors.bgLight,
                border: Border.all(color: AppColors.border),
                borderRadius: BorderRadius.circular(16),
              ),
              child: Row(
                children: [
                  Icon(
                    completed
                        ? Icons.check_circle
                        : unlocked
                            ? Icons.play_circle_outline
                            : Icons.lock_outline,
                    color: completed ? AppColors.green400 : AppColors.purple400,
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Text('${lesson.order}. ${lesson.title}',
                        style: const TextStyle(fontSize: 14, fontWeight: FontWeight.w500)),
                  ),
                  if (unlocked)
                    IconButton(
                      icon: const Icon(Icons.chevron_right),
                      onPressed: () async {
                        await Navigator.of(context).push(MaterialPageRoute(
                            builder: (_) => LessonViewerScreen(
                                lesson: lesson, studentId: widget.studentId, packTitle: widget.pack.title)));
                        setState(() {});
                      },
                    ),
                ],
              ),
            ),
          );
        },
      ),
    );
  }
}

class LessonViewerScreen extends StatefulWidget {
  final Lesson lesson;
  final String studentId;
  final String packTitle;
  const LessonViewerScreen({super.key, required this.lesson, required this.studentId, required this.packTitle});
  @override
  State<LessonViewerScreen> createState() => _LessonViewerScreenState();
}

class _LessonViewerScreenState extends State<LessonViewerScreen> {
  bool completed = false;

  @override
  void initState() {
    super.initState();
    completed = StorageService.instance.isLessonCompleted(widget.studentId, widget.lesson.id);
    _logOpened();
  }

  Future<void> _logOpened() async {
    await StorageService.instance.addProgressEvent(ProgressEvent(
      id: newId(),
      studentId: widget.studentId,
      type: ProgressType.lessonOpened,
      lessonId: widget.lesson.id,
      createdAt: DateTime.now(),
    ));
  }

  Future<void> _markComplete() async {
    await StorageService.instance.markLessonCompleted(widget.studentId, widget.lesson.id);
    await StorageService.instance.addProgressEvent(ProgressEvent(
      id: newId(),
      studentId: widget.studentId,
      type: ProgressType.lessonCompleted,
      lessonId: widget.lesson.id,
      createdAt: DateTime.now(),
    ));
    setState(() => completed = true);
    if (mounted) {
      ScaffoldMessenger.of(context)
          .showSnackBar(const SnackBar(content: Text('Lesson marked complete')));
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: Text(widget.packTitle)),
      body: Column(
        children: [
          Expanded(
            child: Markdown(
              padding: const EdgeInsets.all(20),
              data: widget.lesson.contentMarkdown,
              styleSheet: MarkdownStyleSheet(
                h1: Theme.of(context).textTheme.headlineMedium,
                h2: Theme.of(context).textTheme.titleLarge,
                p: Theme.of(context).textTheme.bodyLarge,
                listBullet: Theme.of(context).textTheme.bodyLarge,
              ),
            ),
          ),
          Container(
            padding: const EdgeInsets.all(16),
            decoration: const BoxDecoration(
              color: Colors.white,
              border: Border(top: BorderSide(color: AppColors.border)),
            ),
            child: Row(
              children: [
                Expanded(
                  child: OutlinedButton(
                    onPressed: completed ? null : _markComplete,
                    child: Text(completed ? 'Completed' : 'Mark complete'),
                  ),
                ),
                if (widget.lesson.quiz != null) ...[
                  const SizedBox(width: 10),
                  Expanded(
                    child: ElevatedButton(
                      onPressed: () => Navigator.of(context).push(MaterialPageRoute(
                          builder: (_) => QuizScreen(
                              quiz: widget.lesson.quiz!,
                              lessonId: widget.lesson.id,
                              studentId: widget.studentId))),
                      child: const Text('Take quiz'),
                    ),
                  ),
                ],
              ],
            ),
          ),
        ],
      ),
    );
  }
}
