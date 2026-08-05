import 'package:flutter/material.dart';
import '../services/storage_service.dart';
import '../theme/app_theme.dart';
import 'onboarding_screen.dart';
import 'profile_screens.dart';
import 'home_shell.dart';

class SplashScreen extends StatefulWidget {
  const SplashScreen({super.key});
  @override
  State<SplashScreen> createState() => _SplashScreenState();
}

class _SplashScreenState extends State<SplashScreen> {
  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) => _route());
  }

  Future<void> _route() async {
    await Future.delayed(const Duration(milliseconds: 400));
    if (!mounted) return;
    final profiles = StorageService.instance.getProfiles();
    final activeId = StorageService.instance.activeProfileId;

    Widget next;
    if (profiles.isEmpty) {
      next = const OnboardingScreen();
    } else if (activeId != null && profiles.any((p) => p.id == activeId)) {
      next = const HomeShell();
    } else {
      next = const ProfilePickerScreen();
    }
    Navigator.of(context).pushReplacement(MaterialPageRoute(builder: (_) => next));
  }

  @override
  Widget build(BuildContext context) {
    return const Scaffold(
      backgroundColor: AppColors.purple900,
      body: Center(
        child: Icon(Icons.school_rounded, color: AppColors.yellow400, size: 56),
      ),
    );
  }
}
