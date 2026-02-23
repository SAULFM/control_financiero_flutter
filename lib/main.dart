import 'package:flutter/material.dart';
import 'pages/login_page.dart';
import 'pages/home_page.dart';
import 'package:shared_preferences/shared_preferences.dart';

void main() {
  runApp(const MyApp());
}

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      debugShowCheckedModeBanner: false,
      title: 'Control Financiero',
      home: const CheckAuthPage(),
    );
  }
}

class CheckAuthPage extends StatelessWidget {
  const CheckAuthPage({super.key});

  Future<bool> _isLogged() async {
    final prefs = await SharedPreferences.getInstance();
    return prefs.getBool('logueado') ?? false;
  }

  @override
  Widget build(BuildContext context) {
    return FutureBuilder<bool>(
      future: _isLogged(),
      builder: (context, snapshot) {
        if (!snapshot.hasData) {
          return const Scaffold(
            body: Center(child: CircularProgressIndicator()),
          );
        }

        if (snapshot.data!) {
          return const HomePage();
        } else {
          return LoginPage();
        }
      },
    );
  }
}


