import 'package:flutter/material.dart';
import '../data/sample_content.dart';
import '../models.dart';
import '../services/storage_service.dart';
import '../theme/app_theme.dart';
import '../widgets/common_widgets.dart';
import 'lesson_screens.dart';

class CoursesTab extends StatefulWidget {
  final String studentId;
  const CoursesTab({super.key, required this.studentId});
  @override
  State<CoursesTab> createState() => _CoursesTabState();
}

class _CoursesTabState extends State<CoursesTab> {
  String? downloadingId;

  Future<void> _download(LessonPack pack) async {
    setState(() => downloadingId = pack.id);
    // Simulated atomic download — either the whole pack "unpacks" or we
    // retry, matching PRD 7.2's all-or-nothing content pack approach.
    await Future.delayed(const Duration(milliseconds: 900));
    await StorageService.instance.markPackDownloaded(pack.id);
    if (!mounted) return;
    setState(() => downloadingId = null);
  }

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.all(20),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text('Available courses', style: Theme.of(context).textTheme.titleLarge),
          const SizedBox(height: 4),
          const Text('Download once, use fully offline afterward.',
              style: TextStyle(fontSize: 12, color: AppColors.textSecondary)),
          const SizedBox(height: 18),
          Expanded(
            child: ListView.separated(
              itemCount: availableLessonPacks.length,
              separatorBuilder: (_, __) => const SizedBox(height: 12),
              itemBuilder: (context, i) {
                final pack = availableLessonPacks[i];
                final downloaded = StorageService.instance.isPackDownloaded(pack.id);
                return CourseDownloadCard(
                  subject: pack.subject,
                  title: pack.title,
                  lessonCount: pack.lessons.length,
                  sizeMB: pack.sizeMB,
                  downloaded: downloaded,
                  downloading: downloadingId == pack.id,
                  color: AppColors.subjectColors[i % AppColors.subjectColors.length],
                  onDownload: () => _download(pack),
                  onOpen: () => Navigator.of(context).push(MaterialPageRoute(
                      builder: (_) => LessonListScreen(pack: pack, studentId: widget.studentId))),
                );
              },
            ),
          ),
        ],
      ),
    );
  }
}
