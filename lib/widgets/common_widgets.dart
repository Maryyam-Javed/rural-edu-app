import 'package:flutter/material.dart';
import '../theme/app_theme.dart';
import '../services/sync_service.dart';

class StatCard extends StatelessWidget {
  final IconData icon;
  final String value;
  final String label;
  final Color bg;
  final Color fg;

  const StatCard({
    super.key,
    required this.icon,
    required this.value,
    required this.label,
    required this.bg,
    required this.fg,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(color: bg, borderRadius: BorderRadius.circular(16)),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Icon(icon, color: fg, size: 20),
          const SizedBox(height: 8),
          Text(value,
              style: Theme.of(context)
                  .textTheme
                  .titleLarge
                  ?.copyWith(color: fg, fontSize: 18)),
          const SizedBox(height: 2),
          Text(label, style: TextStyle(fontSize: 11, color: fg.withOpacity(0.85))),
        ],
      ),
    );
  }
}

/// Animated progress row used on the dashboard for each in-progress pack.
class SubjectProgressRow extends StatelessWidget {
  final String initial;
  final String title;
  final double progress; // 0..1
  final Color color;
  final VoidCallback onTap;

  const SubjectProgressRow({
    super.key,
    required this.initial,
    required this.title,
    required this.progress,
    required this.color,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(12),
      child: Padding(
        padding: const EdgeInsets.symmetric(vertical: 8),
        child: Row(
          children: [
            Container(
              width: 38,
              height: 38,
              decoration:
                  BoxDecoration(color: color, borderRadius: BorderRadius.circular(11)),
              alignment: Alignment.center,
              child: Text(initial,
                  style: const TextStyle(
                      color: Colors.white, fontWeight: FontWeight.w600, fontSize: 13)),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(title,
                      style: const TextStyle(fontSize: 13, fontWeight: FontWeight.w500)),
                  const SizedBox(height: 5),
                  ClipRRect(
                    borderRadius: BorderRadius.circular(100),
                    child: TweenAnimationBuilder<double>(
                      tween: Tween(begin: 0, end: progress.clamp(0, 1)),
                      duration: const Duration(milliseconds: 600),
                      curve: Curves.easeOutCubic,
                      builder: (context, value, _) => LinearProgressIndicator(
                        value: value,
                        minHeight: 5,
                        backgroundColor: color.withOpacity(0.15),
                        valueColor: AlwaysStoppedAnimation(color),
                      ),
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(width: 8),
            Text('${(progress * 100).round()}%',
                style: const TextStyle(fontSize: 12, color: AppColors.textSecondary)),
          ],
        ),
      ),
    );
  }
}

class CourseDownloadCard extends StatelessWidget {
  final String subject;
  final String title;
  final int lessonCount;
  final double sizeMB;
  final bool downloaded;
  final bool downloading;
  final VoidCallback onDownload;
  final VoidCallback onOpen;
  final Color color;

  const CourseDownloadCard({
    super.key,
    required this.subject,
    required this.title,
    required this.lessonCount,
    required this.sizeMB,
    required this.downloaded,
    required this.downloading,
    required this.onDownload,
    required this.onOpen,
    required this.color,
  });

  @override
  Widget build(BuildContext context) {
    return InkWell(
      onTap: downloaded ? onOpen : null,
      borderRadius: BorderRadius.circular(kCardRadius),
      child: Container(
        padding: const EdgeInsets.all(16),
        decoration: BoxDecoration(
          color: color.withOpacity(0.12),
          borderRadius: BorderRadius.circular(kCardRadius),
        ),
        child: Row(
          children: [
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text('$subject · $lessonCount lessons · ${sizeMB.toStringAsFixed(1)} MB',
                      style: TextStyle(fontSize: 11, color: color)),
                  const SizedBox(height: 4),
                  Text(title,
                      style: const TextStyle(fontSize: 15, fontWeight: FontWeight.w600)),
                ],
              ),
            ),
            const SizedBox(width: 8),
            if (downloading)
              const SizedBox(
                  width: 22, height: 22, child: CircularProgressIndicator(strokeWidth: 2.5))
            else if (downloaded)
              Icon(Icons.check_circle, color: color)
            else
              ElevatedButton(
                onPressed: onDownload,
                style: ElevatedButton.styleFrom(
                  backgroundColor: AppColors.textPrimary,
                  foregroundColor: AppColors.yellow400,
                  minimumSize: const Size(0, 36),
                  padding: const EdgeInsets.symmetric(horizontal: 16),
                ),
                child: const Text('Download', style: TextStyle(fontSize: 12)),
              ),
          ],
        ),
      ),
    );
  }
}

class PinDots extends StatelessWidget {
  final int length;
  final int filled;
  const PinDots({super.key, required this.length, required this.filled});

  @override
  Widget build(BuildContext context) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.center,
      children: List.generate(length, (i) {
        final isFilled = i < filled;
        return AnimatedContainer(
          duration: const Duration(milliseconds: 150),
          margin: const EdgeInsets.symmetric(horizontal: 6),
          width: 14,
          height: 14,
          decoration: BoxDecoration(
            shape: BoxShape.circle,
            color: isFilled ? AppColors.yellow400 : Colors.transparent,
            border: Border.all(color: isFilled ? AppColors.yellow400 : Colors.grey.shade600),
          ),
        );
      }),
    );
  }
}

class SyncBadge extends StatelessWidget {
  final SyncState state;
  final DateTime? lastSync;
  final VoidCallback onSyncNow;

  const SyncBadge({super.key, required this.state, required this.lastSync, required this.onSyncNow});

  @override
  Widget build(BuildContext context) {
    Color dot;
    String label;
    switch (state) {
      case SyncState.upToDate:
        dot = AppColors.green400;
        label = lastSync == null
            ? 'Up to date'
            : 'Up to date · ${TimeOfDay.fromDateTime(lastSync!).format(context)}';
        break;
      case SyncState.syncing:
        dot = AppColors.yellow600;
        label = 'Syncing…';
        break;
      case SyncState.offline:
        dot = Colors.grey;
        label = 'Offline · will sync later';
        break;
    }
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        if (state == SyncState.syncing)
          const SizedBox(
              width: 8, height: 8, child: CircularProgressIndicator(strokeWidth: 1.5))
        else
          Container(width: 8, height: 8, decoration: BoxDecoration(color: dot, shape: BoxShape.circle)),
        const SizedBox(width: 6),
        Text(label, style: const TextStyle(fontSize: 12, color: AppColors.textSecondary)),
        const SizedBox(width: 10),
        GestureDetector(
          onTap: onSyncNow,
          child: const Text('Sync now',
              style: TextStyle(fontSize: 12, color: AppColors.purple600, fontWeight: FontWeight.w500)),
        ),
      ],
    );
  }
}
