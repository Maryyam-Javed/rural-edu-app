import 'package:flutter/material.dart';
import '../models/lesson_pack.dart';
import '../services/local_db_service.dart';
import 'lesson_view_screen.dart';

/// PRD 5.2 step 2: "lesson list per course, progress indicators
/// (done/in-progress/locked)". Lessons unlock sequentially — a simple,
/// predictable progression that works with zero connectivity.
class LessonListScreen extends StatefulWidget {
  final LessonPack pack;
  const LessonListScreen({super.key, required this.pack});

  @override
  State<LessonListScreen> createState() => _LessonListScreenState();
}

class _LessonListScreenState extends State<LessonListScreen> {
  @override
  Widget build(BuildContext context) {
    final student = LocalDbService.activeStudent;
    final lessons = widget.pack.lessons;

    return Scaffold(
      appBar: AppBar(title: Text(widget.pack.title)),
      body: ListView.builder(
        padding: const EdgeInsets.all(12),
        itemCount: lessons.length,
        itemBuilder: (ctx, i) {
          final lesson = lessons[i];
          final progress = student == null
              ? null
              : LocalDbService.getProgress(student.id, lesson.id);
          final completed = progress?['completed'] == true;
          final score = progress?['quizScore'];

          final prevCompleted = i == 0 ||
              (student != null &&
                  LocalDbService.getProgress(student.id, lessons[i - 1].id)
                          ?['completed'] ==
                      true);
          final locked = !prevCompleted;

          IconData icon;
          Color color;
          if (completed) {
            icon = Icons.check_circle;
            color = Colors.green;
          } else if (locked) {
            icon = Icons.lock_outline;
            color = Colors.grey;
          } else {
            icon = Icons.play_circle_outline;
            color = Colors.teal;
          }

          return Card(
            child: ListTile(
              leading: Icon(icon, color: color),
              title: Text('${i + 1}. ${lesson.title}'),
              subtitle: score != null
                  ? Text('Quiz score: ${(score * 100).toStringAsFixed(0)}%')
                  : null,
              enabled: !locked,
              onTap: locked
                  ? null
                  : () => Navigator.of(context)
                      .push(MaterialPageRoute(
                          builder: (_) => LessonViewScreen(lesson: lesson)))
                      .then((_) => setState(() {})),
            ),
          );
        },
      ),
    );
  }
}
