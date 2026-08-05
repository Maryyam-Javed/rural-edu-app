import 'package:flutter/material.dart';
import '../services/local_db_service.dart';
import 'profile_select_screen.dart';
import 'home_screen.dart';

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

  void _route() {
    final active = LocalDbService.activeStudent;
    Navigator.of(context).pushReplacement(
      MaterialPageRoute(
        builder: (_) =>
            active != null ? const HomeScreen() : const ProfileSelectScreen(),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return const Scaffold(
      body: Center(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(Icons.school, size: 64, color: Colors.teal),
            SizedBox(height: 16),
            Text('Rural Learn', style: TextStyle(fontSize: 22)),
            SizedBox(height: 24),
            CircularProgressIndicator(),
          ],
        ),
      ),
    );
  }
}
