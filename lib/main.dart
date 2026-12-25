import 'package:flutter/material.dart';
import 'Login.dart';
import 'signin.dart';
import 'home_page.dart';
import 'remedies_page.dart';
import 'medical_store_page.dart';
import 'clinic_page.dart';
import 'profile_page.dart';

void main() {
  runApp(const MedicalApp());
}

class MedicalApp extends StatefulWidget {
  const MedicalApp({super.key});

  @override
  _MedicalAppState createState() => _MedicalAppState();
}

class _MedicalAppState extends State<MedicalApp> {
  ThemeMode _themeMode = ThemeMode.light;

  void _toggleTheme() {
    setState(() {
      _themeMode =
          _themeMode == ThemeMode.light ? ThemeMode.dark : ThemeMode.light;
    });
  }

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'MedicalApp',
      theme: ThemeData(
        primarySwatch: Colors.blue,
        brightness: Brightness.light,
      ),
      darkTheme: ThemeData(
        primarySwatch: Colors.blue,
        brightness: Brightness.dark,
      ),
      themeMode: _themeMode,
      debugShowCheckedModeBanner: false,
      initialRoute: '/signup',
      routes: {
       '/login': (context) => const LoginPage(),

        '/signup': (context) => const SignUpPage(),
        '/signin': (context) => const SignUpPage(),
        '/home': (context) => HomePage(
              toggleTheme: _toggleTheme,
            ),
        '/remedies': (context) => const RemediesPage(),
        '/medical_store': (context) => const MedicalStorePage(),
        '/clinic': (context) => const ClinicPage(),
        '/profile': (context) => const UserProfileScreen(),
      },
    );
  }
}
