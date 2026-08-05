import 'package:flutter/material.dart';
import '../models/student.dart';
import '../services/local_db_service.dart';
import 'new_profile_screen.dart';
import 'home_screen.dart';

/// PRD 4/10: "shared-device support" via a lightweight PIN-based
/// profile switcher — no full auth needed.
class ProfileSelectScreen extends StatefulWidget {
  const ProfileSelectScreen({super.key});

  @override
  State<ProfileSelectScreen> createState() => _ProfileSelectScreenState();
}

class _ProfileSelectScreenState extends State<ProfileSelectScreen> {
  @override
  Widget build(BuildContext context) {
    final students = LocalDbService.allStudents;

    return Scaffold(
      appBar: AppBar(title: const Text('Who is learning today?')),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          ...students.map((s) => Card(
                child: ListTile(
                  leading: CircleAvatar(child: Text(s.name[0].toUpperCase())),
                  title: Text(s.name),
                  subtitle: Text('Class: ${s.classCode}'),
                  onTap: () => _promptPin(s),
                ),
              )),
          const SizedBox(height: 12),
          OutlinedButton.icon(
            icon: const Icon(Icons.person_add),
            label: const Text('New Profile'),
            onPressed: () async {
              await Navigator.of(context).push(
                MaterialPageRoute(builder: (_) => const NewProfileScreen()),
              );
              setState(() {});
            },
          ),
        ],
      ),
    );
  }

  Future<void> _promptPin(Student s) async {
    final controller = TextEditingController();
    final ok = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: Text('Enter PIN for ${s.name}'),
        content: TextField(
          controller: controller,
          keyboardType: TextInputType.number,
          obscureText: true,
          maxLength: 4,
          decoration: const InputDecoration(hintText: '4-digit PIN'),
        ),
        actions: [
          TextButton(
              onPressed: () => Navigator.pop(ctx, false),
              child: const Text('Cancel')),
          FilledButton(
              onPressed: () => Navigator.pop(ctx, controller.text == s.pin),
              child: const Text('Go')),
        ],
      ),
    );

    if (ok == true) {
      await LocalDbService.setActiveProfile(s.id);
      if (!mounted) return;
      Navigator.of(context).pushReplacement(
        MaterialPageRoute(builder: (_) => const HomeScreen()),
      );
    } else if (ok == false && mounted) {
      ScaffoldMessenger.of(context)
          .showSnackBar(const SnackBar(content: Text('Incorrect PIN')));
    }
  }
}
