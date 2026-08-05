import 'package:flutter/material.dart';
import '../services/storage_service.dart';
import '../services/sync_service.dart';
import '../theme/app_theme.dart';
import 'dashboard_tab.dart';
import 'courses_tab.dart';
import 'profile_tab.dart';

class HomeShell extends StatefulWidget {
  const HomeShell({super.key});
  @override
  State<HomeShell> createState() => _HomeShellState();
}

class _HomeShellState extends State<HomeShell> {
  int index = 0;
  late String studentId;

  @override
  void initState() {
    super.initState();
    studentId = StorageService.instance.activeProfileId!;
    // Sync eagerly on app open/resume rather than relying only on
    // background workers (PRD risk note 10: OEM battery optimization).
    SyncService.instance.start(studentId);
  }

  @override
  Widget build(BuildContext context) {
    final tabs = [
      DashboardTab(studentId: studentId),
      CoursesTab(studentId: studentId),
      ProfileTab(studentId: studentId),
    ];
    return Scaffold(
      body: SafeArea(child: tabs[index]),
      bottomNavigationBar: NavigationBar(
        selectedIndex: index,
        onDestinationSelected: (i) => setState(() => index = i),
        backgroundColor: Colors.white,
        indicatorColor: AppColors.purple50,
        destinations: const [
          NavigationDestination(icon: Icon(Icons.home_outlined), selectedIcon: Icon(Icons.home), label: 'Home'),
          NavigationDestination(icon: Icon(Icons.menu_book_outlined), selectedIcon: Icon(Icons.menu_book), label: 'Courses'),
          NavigationDestination(icon: Icon(Icons.person_outline), selectedIcon: Icon(Icons.person), label: 'Profile'),
        ],
      ),
    );
  }
}
