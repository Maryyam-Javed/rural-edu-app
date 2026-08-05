import 'package:flutter/material.dart';
import '../theme/app_theme.dart';
import 'profile_screens.dart';

class OnboardingScreen extends StatelessWidget {
  const OnboardingScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.purple50,
      body: SafeArea(
        child: Padding(
          padding: const EdgeInsets.all(24),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const Spacer(),
              Text('Learn anywhere,\neven without internet',
                  style: Theme.of(context)
                      .textTheme
                      .displayLarge
                      ?.copyWith(color: AppColors.purple900, fontSize: 30)),
              const SizedBox(height: 10),
              const Text(
                'Download a lesson once. Study offline, anytime — your progress syncs itself when you\'re back online.',
                style: TextStyle(fontSize: 14, color: AppColors.purple600, height: 1.5),
              ),
              const SizedBox(height: 28),
              Container(
                height: 160,
                width: double.infinity,
                decoration: BoxDecoration(
                    color: Colors.white.withOpacity(0.5),
                    borderRadius: BorderRadius.circular(24)),
                child: const Center(
                  child: Icon(Icons.cloud_off_rounded, size: 56, color: AppColors.purple400),
                ),
              ),
              const Spacer(),
              ElevatedButton(
                onPressed: () {
                  Navigator.of(context).pushReplacement(
                      MaterialPageRoute(builder: (_) => const ProfilePickerScreen()));
                },
                style: ElevatedButton.styleFrom(
                  backgroundColor: AppColors.purple900,
                  foregroundColor: AppColors.yellow400,
                ),
                child: const Text('Get started'),
              ),
              const SizedBox(height: 12),
            ],
          ),
        ),
      ),
    );
  }
}
