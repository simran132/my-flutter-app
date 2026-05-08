 import 'dart:async';
import 'package:flutter/material.dart';
import 'login_screen.dart';

class SplashScreen extends StatefulWidget {
  const SplashScreen({super.key});

  @override
  State<SplashScreen> createState() => _SplashScreenState();
}

class _SplashScreenState extends State<SplashScreen> {
  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      Timer(const Duration(seconds: 1), () {
        if (!mounted) return;
        Navigator.pushReplacement(
          context,
          MaterialPageRoute(builder: (_) => const LoginScreen()),
        );
      });
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      // use a contrasting background and the splash image so it is visible
      backgroundColor: Colors.blueGrey[50],
      body: Center(
        child: Image.asset(
          'assets/images/splash.png',
          width: 260,
          fit: BoxFit.contain,
          errorBuilder: (c, e, s) => Image.asset(
            'assets/images/unibite.png',
            width: 200,
            fit: BoxFit.contain,
          ),
        ),
      ),
    );
  }
}   