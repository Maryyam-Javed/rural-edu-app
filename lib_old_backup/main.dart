import 'package:flutter/material.dart';
import 'services/local_db_service.dart';
import 'services/connectivity_service.dart';
import 'screens/splash_screen.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await LocalDbService.init();
  await ConnectivityService.instance.start();
  runApp(const RuralEduApp());
}

class RuralEduApp extends StatelessWidget {
  const RuralEduApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Rural Learn',
      debugShowCheckedModeBanner: false,
      theme: ThemeData(
        useMaterial3: true,
        colorSchemeSeed: Colors.teal,
        // Larger touch targets / simple visuals: friendlier on small,
        // low-end Android screens (PRD 4: shared low-end devices).
        visualDensity: VisualDensity.comfortable,
      ),
      home: const SplashScreen(),
    );
  }
}
