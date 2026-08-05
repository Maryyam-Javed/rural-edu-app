import 'package:flutter/material.dart';
import '../data/sample_content.dart';
import '../models.dart';
import '../services/storage_service.dart';
import '../services/sync_service.dart';
import '../theme/app_theme.dart';
import '../widgets/common_widgets.dart';
import 'lesson_screens.dart';

class DashboardTab extends StatefulWidget {
  final String studentId;
  const DashboardTab({super.key, required this.studentId});
  @override
  State<DashboardTab> createState() => _DashboardTabState();
}

class _DashboardTabState extends State<DashboardTab> {
  late StudentProfile student;

  @override
  void initState() {
    super.initState();
    student = StorageService.instance.getProfiles().firstWhere((p) => p.id == widget.studentId);
  }

  double _packProgress(LessonPack pack) {
    if (pack.lessons.isEmpty) return 0;
    final done = pack.lessons
        .where((l) => StorageService.instance.isLessonCompleted(widget.studentId, l.id))
        .length;
    return done / pack.lessons.length;
  }

  @override
  Widget build(BuildContext context) {
    final downloadedIds = StorageService.instance.downloadedPackIds;
    final downloadedPacks =
        availableLessonPacks.where((p) => downloadedIds.contains(p.id)).toList();
    final events = StorageService.instance.allEventsForStudent(widget.studentId);
    final lessonsThisWeek =
        events.where((e) => e.type == ProgressType.lessonCompleted).length;
    final quizzesPassed = events
        .where((e) => e.type == ProgressType.quizSubmitted && (e.score ?? 0) >= 0.7)
        .length;
    final studyHours = (events.length * 6) / 60; // rough estimate for demo

    return RefreshIndicator(
      onRefresh: () => SyncService.instance.syncNow(widget.studentId),
      child: ListView(
        padding: const EdgeInsets.all(20),
        children: [
          Row(
            children: [
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text('Hello, ${student.name}',
                        style: Theme.of(context).textTheme.titleLarge),
                    const Text('Welcome back to your learning',
                        style: TextStyle(fontSize: 12, color: AppColors.textSecondary)),
                  ],
                ),
              ),
              CircleAvatar(
                backgroundColor:
                    AppColors.subjectColors[student.avatarColorIndex % AppColors.subjectColors.length],
                child: Text(student.name[0].toUpperCase(),
                    style: const TextStyle(color: Colors.white, fontWeight: FontWeight.w600)),
              ),
            ],
          ),
          const SizedBox(height: 8),
          StreamBuilder<SyncState>(
            stream: SyncService.instance.stateStream,
            initialData: SyncService.instance.lastState,
            builder: (context, snap) => SyncBadge(
              state: snap.data ?? SyncState.offline,
              lastSync: StorageService.instance.lastSyncTime,
              onSyncNow: () => SyncService.instance.syncNow(widget.studentId),
            ),
          ),
          const SizedBox(height: 18),
          GridView.count(
            crossAxisCount: 2,
            shrinkWrap: true,
            physics: const NeverScrollableScrollPhysics(),
            mainAxisSpacing: 10,
            crossAxisSpacing: 10,
            childAspectRatio: 1.5,
            children: [
              StatCard(
                  icon: Icons.track_changes,
                  value: '$lessonsThisWeek',
                  label: 'Lessons completed',
                  bg: AppColors.purple50,
                  fg: AppColors.purple600),
              StatCard(
                  icon: Icons.emoji_events_outlined,
                  value: '$quizzesPassed',
                  label: 'Quizzes passed',
                  bg: AppColors.coral50,
                  fg: AppColors.coral600),
              StatCard(
                  icon: Icons.access_time,
                  value: '${studyHours.toStringAsFixed(1)}h',
                  label: 'Study time',
                  bg: AppColors.yellow50,
                  fg: AppColors.yellow600),
              StatCard(
                  icon: Icons.cloud_done_outlined,
                  value: events.isEmpty
                      ? '100%'
                      : '${(100 * events.where((e) => e.synced).length / events.length).round()}%',
                  label: 'Synced',
                  bg: AppColors.green50,
                  fg: AppColors.green600),
            ],
          ),
          const SizedBox(height: 22),
          if (downloadedPacks.isEmpty) ...[
            const SizedBox(height: 12),
            const Icon(Icons.download_rounded, size: 40, color: AppColors.textMuted),
            const SizedBox(height: 8),
            const Text('No courses downloaded yet',
                style: TextStyle(fontWeight: FontWeight.w500), textAlign: TextAlign.center),
            const Text('Go to the Courses tab to download one while you have a connection.',
                style: TextStyle(fontSize: 12, color: AppColors.textSecondary),
                textAlign: TextAlign.center),
          ] else ...[
            const Text('Your progress', style: TextStyle(fontWeight: FontWeight.w500, fontSize: 14)),
            const SizedBox(height: 6),
            for (final pack in downloadedPacks)
              SubjectProgressRow(
                initial: pack.subject[0],
                title: pack.title,
                progress: _packProgress(pack),
                color: AppColors.subjectColors[availableLessonPacks.indexOf(pack) % AppColors.subjectColors.length],
                onTap: () => Navigator.of(context).push(
                    MaterialPageRoute(builder: (_) => LessonListScreen(pack: pack, studentId: widget.studentId))),
              ),
          ],
        ],
      ),
    );
  }
}
