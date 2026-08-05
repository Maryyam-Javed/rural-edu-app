import 'package:flutter/material.dart';
import '../services/content_service.dart';
import '../services/local_db_service.dart';

/// PRD 5.1 steps 2-4 + P1 "Download size estimator before downloading."
class CourseDownloadScreen extends StatefulWidget {
  const CourseDownloadScreen({super.key});

  @override
  State<CourseDownloadScreen> createState() => _CourseDownloadScreenState();
}

class _CourseDownloadScreenState extends State<CourseDownloadScreen> {
  late Future<List<Map<String, dynamic>>> _manifest;
  final Set<String> _downloading = {};

  @override
  void initState() {
    super.initState();
    _manifest = ContentService.fetchAvailablePacks();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Available courses')),
      body: FutureBuilder<List<Map<String, dynamic>>>(
        future: _manifest,
        builder: (ctx, snap) {
          if (snap.connectionState != ConnectionState.done) {
            return const Center(child: CircularProgressIndicator());
          }
          final packs = snap.data ?? [];
          if (packs.isEmpty) {
            return const Center(child: Text('No courses available.'));
          }
          return ListView.builder(
            padding: const EdgeInsets.all(12),
            itemCount: packs.length,
            itemBuilder: (ctx, i) {
              final p = packs[i];
              final id = p['id'] as String;
              final alreadyDownloaded =
                  LocalDbService.downloadedPackIds.contains(id);
              final sizeMb = ((p['sizeBytes'] as num) / (1024 * 1024))
                  .toStringAsFixed(2);
              final isDownloading = _downloading.contains(id);

              return Card(
                child: ListTile(
                  leading: const Icon(Icons.menu_book_outlined),
                  title: Text(p['title']),
                  subtitle: Text('${p['subject']} • ~$sizeMb MB'),
                  trailing: alreadyDownloaded
                      ? const Icon(Icons.check_circle, color: Colors.green)
                      : isDownloading
                          ? const SizedBox(
                              width: 20,
                              height: 20,
                              child: CircularProgressIndicator(strokeWidth: 2))
                          : FilledButton(
                              onPressed: () => _download(id, p['version']),
                              child: const Text('Download'),
                            ),
                ),
              );
            },
          );
        },
      ),
    );
  }

  Future<void> _download(String id, int version) async {
    setState(() => _downloading.add(id));
    try {
      await ContentService.downloadPack(id, version);
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Course downloaded — available offline now.')),
      );
    } catch (e) {
      if (!mounted) return;
      ScaffoldMessenger.of(context)
          .showSnackBar(SnackBar(content: Text('Download failed: $e')));
    } finally {
      if (mounted) setState(() => _downloading.remove(id));
    }
  }
}
