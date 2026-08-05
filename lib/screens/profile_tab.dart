import 'package:flutter/material.dart';
import '../models.dart';
import '../services/storage_service.dart';
import '../theme/app_theme.dart';
import 'profile_screens.dart';

class ProfileTab extends StatelessWidget {
  final String studentId;
  const ProfileTab({super.key, required this.studentId});

  @override
  Widget build(BuildContext context) {
    final student = StorageService.instance.getProfiles().firstWhere((p) => p.id == studentId);
    final color = AppColors.subjectColors[student.avatarColorIndex % AppColors.subjectColors.length];
    final unsynced = StorageService.instance.unsyncedEvents(studentId).length;

    return Padding(
      padding: const EdgeInsets.all(20),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text('My profile', style: Theme.of(context).textTheme.titleLarge),
          const SizedBox(height: 20),
          Center(
            child: Column(
              children: [
                CircleAvatar(
                  radius: 34,
                  backgroundColor: color,
                  child: Text(student.name[0].toUpperCase(),
                      style: const TextStyle(color: Colors.white, fontSize: 26, fontWeight: FontWeight.w600)),
                ),
                const SizedBox(height: 10),
                Text(student.name, style: Theme.of(context).textTheme.titleMedium),
                Text('Class ${student.classCode}',
                    style: const TextStyle(fontSize: 12, color: AppColors.textSecondary)),
              ],
            ),
          ),
          const SizedBox(height: 20),
          Container(
            padding: const EdgeInsets.all(16),
            decoration: BoxDecoration(color: AppColors.yellow50, borderRadius: BorderRadius.circular(kCardRadius)),
            child: Row(
              children: [
                const Icon(Icons.cloud_queue, color: AppColors.yellow600),
                const SizedBox(width: 10),
                Expanded(
                  child: Text(
                    unsynced == 0
                        ? 'All progress synced'
                        : '$unsynced item(s) waiting to sync — will send automatically when online.',
                    style: const TextStyle(fontSize: 13),
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: 16),
          _tile(context, Icons.settings_outlined, 'Settings'),
          _tile(context, Icons.help_outline, 'Support'),
          _tile(context, Icons.info_outline, 'About the app'),
          const Spacer(),
          OutlinedButton(
            onPressed: () async {
              await StorageService.instance.clearActiveProfile();
              if (!context.mounted) return;
              Navigator.of(context).pushAndRemoveUntil(
                  MaterialPageRoute(builder: (_) => const ProfilePickerScreen()), (r) => false);
            },
            child: const Text('Switch profile'),
          ),
        ],
      ),
    );
  }

  Widget _tile(BuildContext context, IconData icon, String label) {
    return ListTile(
      contentPadding: EdgeInsets.zero,
      leading: Icon(icon, color: AppColors.textSecondary),
      title: Text(label, style: const TextStyle(fontSize: 14)),
      trailing: const Icon(Icons.chevron_right, size: 18, color: AppColors.textMuted),
      onTap: () {},
    );
  }
}
