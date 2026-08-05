import 'package:flutter/material.dart';
import '../models.dart';
import '../services/storage_service.dart';
import '../services/pin_util.dart';
import '../theme/app_theme.dart';
import '../widgets/common_widgets.dart';
import 'home_shell.dart';

/// "Who is learning today?" — lets a shared device switch between
/// multiple local student profiles (PRD 4, feature list P0).
class ProfilePickerScreen extends StatefulWidget {
  const ProfilePickerScreen({super.key});
  @override
  State<ProfilePickerScreen> createState() => _ProfilePickerScreenState();
}

class _ProfilePickerScreenState extends State<ProfilePickerScreen> {
  late List<StudentProfile> profiles;

  @override
  void initState() {
    super.initState();
    profiles = StorageService.instance.getProfiles();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.bgDark,
      body: SafeArea(
        child: Padding(
          padding: const EdgeInsets.all(24),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const SizedBox(height: 16),
              const Text('Welcome back',
                  style: TextStyle(fontSize: 26, fontWeight: FontWeight.w600, color: Colors.white)),
              const SizedBox(height: 4),
              const Text("Who's learning today?",
                  style: TextStyle(fontSize: 13, color: Colors.white54)),
              const SizedBox(height: 24),
              Expanded(
                child: profiles.isEmpty
                    ? const Center(
                        child: Text('No profiles yet on this device',
                            style: TextStyle(color: Colors.white38)))
                    : ListView.separated(
                        itemCount: profiles.length,
                        separatorBuilder: (_, __) => const SizedBox(height: 10),
                        itemBuilder: (context, i) {
                          final p = profiles[i];
                          final color = AppColors.subjectColors[p.avatarColorIndex % AppColors.subjectColors.length];
                          return InkWell(
                            borderRadius: BorderRadius.circular(16),
                            onTap: () => Navigator.of(context).push(MaterialPageRoute(
                                builder: (_) => PinEntryScreen(profile: p))),
                            child: Container(
                              padding: const EdgeInsets.all(14),
                              decoration: BoxDecoration(
                                  color: const Color(0xFF2A2A2A),
                                  borderRadius: BorderRadius.circular(16)),
                              child: Row(
                                children: [
                                  CircleAvatar(
                                    radius: 20,
                                    backgroundColor: color,
                                    child: Text(p.name.isNotEmpty ? p.name[0].toUpperCase() : '?',
                                        style: const TextStyle(color: Colors.white, fontWeight: FontWeight.w600)),
                                  ),
                                  const SizedBox(width: 12),
                                  Column(
                                    crossAxisAlignment: CrossAxisAlignment.start,
                                    children: [
                                      Text(p.name,
                                          style: const TextStyle(color: Colors.white, fontSize: 14, fontWeight: FontWeight.w500)),
                                      Text('Class ${p.classCode}',
                                          style: const TextStyle(color: Colors.white54, fontSize: 11)),
                                    ],
                                  ),
                                  const Spacer(),
                                  const Icon(Icons.chevron_right, color: Colors.white38),
                                ],
                              ),
                            ),
                          );
                        },
                      ),
              ),
              OutlinedButton(
                onPressed: () async {
                  await Navigator.of(context)
                      .push(MaterialPageRoute(builder: (_) => const NewProfileScreen()));
                  setState(() => profiles = StorageService.instance.getProfiles());
                },
                style: OutlinedButton.styleFrom(
                  foregroundColor: AppColors.yellow400,
                  side: const BorderSide(color: Color(0xFF444441)),
                ),
                child: const Text('+ New profile'),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class NewProfileScreen extends StatefulWidget {
  const NewProfileScreen({super.key});
  @override
  State<NewProfileScreen> createState() => _NewProfileScreenState();
}

class _NewProfileScreenState extends State<NewProfileScreen> {
  final nameCtrl = TextEditingController();
  final classCtrl = TextEditingController();
  final pinCtrl = TextEditingController();
  bool saving = false;

  Future<void> _save() async {
    if (nameCtrl.text.trim().isEmpty || classCtrl.text.trim().isEmpty || pinCtrl.text.length != 4) {
      ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Enter your name, class code and a 4-digit PIN')));
      return;
    }
    setState(() => saving = true);
    final profile = StudentProfile(
      id: newId(),
      name: nameCtrl.text.trim(),
      classCode: classCtrl.text.trim(),
      pinHash: hashPin(pinCtrl.text),
      avatarColorIndex: StorageService.instance.getProfiles().length,
      createdAt: DateTime.now(),
    );
    await StorageService.instance.saveProfile(profile);
    await StorageService.instance.setActiveProfile(profile.id);
    if (!mounted) return;
    Navigator.of(context).pushAndRemoveUntil(
        MaterialPageRoute(builder: (_) => const HomeShell()), (route) => false);
  }

  Widget _field(String label, TextEditingController ctrl, {bool obscure = false, TextInputType? type}) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(label, style: const TextStyle(fontSize: 12, color: Colors.white54)),
        const SizedBox(height: 8),
        TextField(
          controller: ctrl,
          obscureText: obscure,
          keyboardType: type,
          maxLength: obscure ? 4 : null,
          style: const TextStyle(color: Colors.white),
          decoration: InputDecoration(
            counterText: '',
            filled: true,
            fillColor: const Color(0xFF2A2A2A),
            border: OutlineInputBorder(borderRadius: BorderRadius.circular(12), borderSide: BorderSide.none),
            contentPadding: const EdgeInsets.all(14),
          ),
        ),
      ],
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.bgDark,
      appBar: AppBar(backgroundColor: AppColors.bgDark, iconTheme: const IconThemeData(color: Colors.white)),
      body: SafeArea(
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 24),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const Text("Who's learning today?",
                  style: TextStyle(fontSize: 22, fontWeight: FontWeight.w600, color: Colors.white)),
              const SizedBox(height: 24),
              _field('Your name', nameCtrl),
              const SizedBox(height: 14),
              _field('Class code (from your teacher)', classCtrl, type: TextInputType.number),
              const SizedBox(height: 14),
              _field('Choose a 4-digit PIN', pinCtrl, obscure: true, type: TextInputType.number),
              const SizedBox(height: 28),
              ElevatedButton(
                onPressed: saving ? null : _save,
                child: saving
                    ? const SizedBox(height: 20, width: 20, child: CircularProgressIndicator(strokeWidth: 2))
                    : const Text('Start learning'),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class PinEntryScreen extends StatefulWidget {
  final StudentProfile profile;
  const PinEntryScreen({super.key, required this.profile});
  @override
  State<PinEntryScreen> createState() => _PinEntryScreenState();
}

class _PinEntryScreenState extends State<PinEntryScreen> {
  String pin = '';
  String? error;

  void _tap(String digit) {
    if (pin.length >= 4) return;
    setState(() {
      pin += digit;
      error = null;
    });
    if (pin.length == 4) _verify();
  }

  void _backspace() {
    if (pin.isEmpty) return;
    setState(() => pin = pin.substring(0, pin.length - 1));
  }

  Future<void> _verify() async {
    if (hashPin(pin) == widget.profile.pinHash) {
      await StorageService.instance.setActiveProfile(widget.profile.id);
      if (!mounted) return;
      Navigator.of(context).pushAndRemoveUntil(
          MaterialPageRoute(builder: (_) => const HomeShell()), (route) => false);
    } else {
      setState(() {
        error = 'Wrong PIN, try again';
        pin = '';
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    final color = AppColors.subjectColors[widget.profile.avatarColorIndex % AppColors.subjectColors.length];
    return Scaffold(
      backgroundColor: AppColors.bgDark,
      appBar: AppBar(backgroundColor: AppColors.bgDark, iconTheme: const IconThemeData(color: Colors.white)),
      body: SafeArea(
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 24),
          child: Column(
            children: [
              Row(
                children: [
                  CircleAvatar(
                    radius: 22,
                    backgroundColor: color,
                    child: Text(widget.profile.name[0].toUpperCase(),
                        style: const TextStyle(color: Colors.white, fontWeight: FontWeight.w600)),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Text('Hi ${widget.profile.name}, enter your PIN',
                        style: const TextStyle(fontSize: 18, fontWeight: FontWeight.w600, color: Colors.white)),
                  ),
                ],
              ),
              const SizedBox(height: 28),
              PinDots(length: 4, filled: pin.length),
              const SizedBox(height: 10),
              if (error != null)
                Text(error!, style: const TextStyle(color: Colors.redAccent, fontSize: 12)),
              const SizedBox(height: 24),
              GridView.count(
                shrinkWrap: true,
                crossAxisCount: 3,
                mainAxisSpacing: 10,
                crossAxisSpacing: 10,
                childAspectRatio: 1.6,
                children: [
                  for (final d in ['1', '2', '3', '4', '5', '6', '7', '8', '9'])
                    _key(d, () => _tap(d)),
                  const SizedBox.shrink(),
                  _key('0', () => _tap('0')),
                  _key('⌫', _backspace),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _key(String label, VoidCallback onTap) {
    return Material(
      color: const Color(0xFF2A2A2A),
      borderRadius: BorderRadius.circular(14),
      child: InkWell(
        borderRadius: BorderRadius.circular(14),
        onTap: onTap,
        child: Center(
          child: Text(label, style: const TextStyle(color: Colors.white, fontSize: 16)),
        ),
      ),
    );
  }
}
