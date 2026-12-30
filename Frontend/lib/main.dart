import 'package:flutter/material.dart';

import 'core/services/monitoring_service.dart';
import 'screens/splash/splash_screen.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();

  await MonitoringService.initialize();

  runApp(
    const GuardianAI(),
  );
}

class GuardianAI extends StatelessWidget {
  const GuardianAI({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      debugShowCheckedModeBanner: false,
      title: "Guardian AI",
      home: const SplashScreen(),
    );
  }
}