import 'package:flutter/material.dart';
import 'models/app_user.dart';
import 'screens/home_screen.dart';
import 'screens/login_screen.dart';
import 'services/storage.dart';
import 'theme.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await Storage.init();
  runApp(const LostFoundApp());
}

class LostFoundApp extends StatefulWidget {
  const LostFoundApp({super.key});

  @override
  State<LostFoundApp> createState() => _LostFoundAppState();
}

class _LostFoundAppState extends State<LostFoundApp> {
  AppUser? _user = AuthService.currentUser(); // stays logged in

  Future<void> _logout() async {
    await AuthService.logout();
    setState(() => _user = null);
  }

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Lost & Found Community',
      debugShowCheckedModeBanner: false,
      theme: buildTheme(),
      home: _user == null
          ? LoginScreen(onLoggedIn: (u) => setState(() => _user = u))
          : HomeScreen(user: _user!, onLogout: _logout),
    );
  }
}
