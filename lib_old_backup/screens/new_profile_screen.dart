import 'package:flutter/material.dart';
import 'package:uuid/uuid.dart';
import '../models/student.dart';
import '../services/local_db_service.dart';
import 'home_screen.dart';

/// PRD 5.1: "Student opens app, selects New Profile, enters name +
/// optional class/grade code from teacher."
class NewProfileScreen extends StatefulWidget {
  const NewProfileScreen({super.key});

  @override
  State<NewProfileScreen> createState() => _NewProfileScreenState();
}

class _NewProfileScreenState extends State<NewProfileScreen> {
  final _formKey = GlobalKey<FormState>();
  final _name = TextEditingController();
  final _classCode = TextEditingController();
  final _pin = TextEditingController();

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('New Profile')),
      body: Padding(
        padding: const EdgeInsets.all(16),
        child: Form(
          key: _formKey,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              TextFormField(
                controller: _name,
                decoration: const InputDecoration(labelText: 'Your name'),
                validator: (v) =>
                    (v == null || v.trim().isEmpty) ? 'Enter your name' : null,
              ),
              const SizedBox(height: 12),
              TextFormField(
                controller: _classCode,
                decoration: const InputDecoration(
                    labelText: 'Class code (from your teacher)'),
                validator: (v) =>
                    (v == null || v.trim().isEmpty) ? 'Enter class code' : null,
              ),
              const SizedBox(height: 12),
              TextFormField(
                controller: _pin,
                decoration:
                    const InputDecoration(labelText: 'Choose a 4-digit PIN'),
                keyboardType: TextInputType.number,
                obscureText: true,
                maxLength: 4,
                validator: (v) =>
                    (v == null || v.length != 4) ? 'PIN must be 4 digits' : null,
              ),
              const SizedBox(height: 12),
              FilledButton(
                onPressed: _submit,
                child: const Text('Start Learning'),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Future<void> _submit() async {
    if (!_formKey.currentState!.validate()) return;
    final student = Student(
      id: const Uuid().v4(),
      name: _name.text.trim(),
      classCode: _classCode.text.trim(),
      pin: _pin.text.trim(),
      createdAt: DateTime.now(),
    );
    await LocalDbService.saveStudent(student);
    await LocalDbService.setActiveProfile(student.id);
    if (!mounted) return;
    Navigator.of(context).pushReplacement(
      MaterialPageRoute(builder: (_) => const HomeScreen()),
    );
  }
}
