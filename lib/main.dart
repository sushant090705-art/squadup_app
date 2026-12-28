import 'package:flutter/material.dart';
import 'core/session.dart';
import 'core/theme.dart';
import 'screens/landing_screen.dart';
import 'screens/auth_screens.dart';
import 'screens/home_shell.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await Session.load();
  runApp(const SquadUpApp());
}

class SquadUpApp extends StatelessWidget {
  const SquadUpApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'SquadUp',
      debugShowCheckedModeBanner: false,
      theme: buildTheme(),
      // Homepage first. Logged-in users go straight to the dashboard.
      home: ValueListenableBuilder<bool>(
        valueListenable: Session.loggedIn,
        builder: (_, loggedIn, __) => loggedIn ? const HomeShell() : const LandingScreen(),
      ),
      routes: {
        '/login': (_) => const LoginScreen(),
        '/register': (_) => const RegisterScreen(),
      },
    );
  }
}