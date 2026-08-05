import 'package:flutter/material.dart';
import '../models/lesson_pack.dart';
import '../services/connectivity_service.dart';
import '../services/content_service.dart';
import '../services/local_db_service.dart';
import '../widgets/sync_status_bar.dart';
import 'course_download_screen.dart';
import 'lesson_list_screen.dart';
import 'profile_select_screen.dart';

/// PRD 5.2: "Sees locally cached course list ... progress indicators."
/// Every read here comes from local storage — this screen works
/// identically with the radio off.
class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  @override
  Widget build(BuildContext context) {
    final student = LocalDbService.activeStudent;
    final packs = ContentService.loadAllDownloadedPacks();

    return Scaffold(
      appBar: AppBar(
        title: Text(student != null ? 'Hi, ${student.name}' : 'Rural Learn'),
        actions: [
          IconButton(
            icon: const Icon(Icons.switch_account),
            tooltip: 'Switch profile',
            onPressed: () async {
              await LocalDbService.clearActiveProfile();
              if (!mounted) return;
              Navigator.of(context).pushReplacement(
                MaterialPageRoute(builder: (_) => const ProfileSelectScreen()),
              );
            },
          ),
        ],
      ),
      body: Column(
        children: [
          SyncStatusBar(connectivity: ConnectivityService.instance),
          Expanded(
            child: packs.isEmpty
                ? _EmptyState(onBrowse: _openDownloadScreen)
                : ListView.builder(
                    padding: const EdgeInsets.all(12),
                    itemCount: packs.length,
                    itemBuilder: (ctx, i) => _PackCard(pack: packs[i]),
                  ),
          ),
        ],
      ),
      floatingActionButton: packs.isEmpty
          ? null
          : FloatingActionButton.extended(
              onPressed: _openDownloadScreen,
              icon: const Icon(Icons.add),
              label: const Text('More courses'),
            ),
    );
  }

  Future<void> _openDownloadScreen() async {
    await Navigator.of(context).push(
      MaterialPageRoute(builder: (_) => const CourseDownloadScreen()),
    );
    setState(() {});
  }
}

class _EmptyState extends StatelessWidget {
  final VoidCallback onBrowse;
  const _EmptyState({required this.onBrowse});

  @override
  Widget build(BuildContext context) {
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(24),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            const Icon(Icons.download_for_offline_outlined,
                size: 56, color: Colors.grey),
            const SizedBox(height: 12),
            const Text(
              'No courses downloaded yet.\nDownload one now (needs a brief connection) '
              'so you can use it fully offline afterward.',
              textAlign: TextAlign.center,
            ),
            const SizedBox(height: 16),
            FilledButton(onPressed: onBrowse, child: const Text('Browse courses')),
          ],
        ),
      ),
    );
  }
}

class _PackCard extends StatelessWidget {
  final LessonPack pack;
  const _PackCard({required this.pack});

  @override
  Widget build(BuildContext context) {
    final student = LocalDbService.activeStudent;
    final total = pack.lessons.length;
    final done = student == null
        ? 0
        : pack.lessons
            .where((l) =>
                LocalDbService.getProgress(student.id, l.id)?['completed'] ==
                true)
            .length;

    return Card(
      child: ListTile(
        leading: const CircleAvatar(child: Icon(Icons.menu_book)),
        title: Text(pack.title),
        subtitle: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text('${pack.subject} • $total lessons'),
            const SizedBox(height: 4),
            LinearProgressIndicator(value: total == 0 ? 0 : done / total),
          ],
        ),
        isThreeLine: true,
        trailing: Text('$done/$total'),
        onTap: () => Navigator.of(context).push(
          MaterialPageRoute(builder: (_) => LessonListScreen(pack: pack)),
        ),
      ),
    );
  }
}
