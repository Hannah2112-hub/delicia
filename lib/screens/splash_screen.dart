import 'dart:async';
import 'package:flutter/material.dart';
import 'package:animate_do/animate_do.dart';
import 'catalog_screen.dart';
import 'home_page.dart';

class SplashScreen extends StatefulWidget {
  const SplashScreen({super.key});
  @override
  State<SplashScreen> createState() => _SplashScreenState();
}

class _SplashScreenState extends State<SplashScreen>
    with SingleTickerProviderStateMixin {
  double _progressValue = 0.0;

  @override
  void initState() {
    super.initState();

    // Simulación de carga con animación
    Timer.periodic(const Duration(milliseconds: 120), (timer) {
      setState(() {
        _progressValue += 0.04;
        if (_progressValue >= 1) {
          _progressValue = 1;
          timer.cancel();
          Future.delayed(const Duration(milliseconds: 500), () {
            Navigator.of(context).pushReplacementNamed(HomePage.routeName);
          });
        }
      });
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFEDE4FF),
      body: Center(
        child: FadeIn(
          duration: const Duration(milliseconds: 900),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              BounceInDown(
                child: SizedBox(
                  width: 150,
                  height: 150,
                  child: Image.asset(
                    'assets/images/logo.png',
                    fit: BoxFit.contain,
                    errorBuilder: (_, __, ___) =>
                        const FlutterLogo(size: 100, style: FlutterLogoStyle.markOnly),
                  ),
                ),
              ),
              const SizedBox(height: 30),
              const Text(
                'Bienvenido a Delicia',
                style: TextStyle(
                  fontSize: 22,
                  fontWeight: FontWeight.bold,
                  color: Color(0xFF7B4BCE),
                ),
              ),
              const SizedBox(height: 24),
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: 60),
                child: ClipRRect(
                  borderRadius: BorderRadius.circular(10),
                  child: LinearProgressIndicator(
                    value: _progressValue,
                    backgroundColor: const Color(0xFFD7C8FA),
                    color: const Color(0xFF9C6ADE),
                    minHeight: 8,
                  ),
                ),
              ),
              const SizedBox(height: 10),
              Text('${(_progressValue * 100).toInt()}%'),
            ],
          ),
        ),
      ),
    );
  }
}
