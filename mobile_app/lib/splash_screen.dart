import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';

class SplashScreen extends StatefulWidget {
  const SplashScreen({super.key});

  @override
  State<SplashScreen> createState() => _SplashScreenState();
}

class _SplashScreenState extends State<SplashScreen> {
  bool _showText = false;

  @override
  void initState() {
    super.initState();
    // Logonun başlamasından 1 saniye sonra yazıları görünür yap
    Future.delayed(const Duration(seconds: 1), () {
      if (mounted) {
        setState(() {
          _showText = true;
        });
      }
    });

    // Toplam animasyon 2 saniye sürüyor, 0.5 saniye de okuma/geçiş payı bırakıp Home'a geç.
    Future.delayed(const Duration(milliseconds: 2500), () {
      if (mounted) {
        context.go('/home');
      }
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Stack(
        fit: StackFit.expand,
        children: [
          // Siyah Arka Plan
          Container(
            color: Colors.black, // Saf siyah #000000
          ),
          
          Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              // Logo Animasyonu (TweenAnimationBuilder)
              TweenAnimationBuilder<double>(
                tween: Tween<double>(begin: 0.8, end: 1.1),
                duration: const Duration(seconds: 2),
                curve: Curves.easeOutCubic,
                builder: (context, scale, child) {
                  return Transform.scale(
                    scale: scale,
                    child: child,
                  );
                },
                child: Container(
                  padding: const EdgeInsets.all(20),
                  decoration: BoxDecoration(
                    shape: BoxShape.circle,
                    color: const Color(0xFFE0E0E0).withOpacity(0.05), // Hafif lüks parlama
                    boxShadow: [
                      BoxShadow(
                        color: const Color(0xFFE0E0E0).withOpacity(0.2),
                        blurRadius: 40,
                        spreadRadius: 2,
                      )
                    ],
                  ),
                  child: Image.asset(
                    'assets/logo.png',
                    width: 100,
                    height: 100,
                  ),
                ),
              ),
              
              const SizedBox(height: 30),
              
              // Yazı Animasyonu (AnimatedOpacity)
              AnimatedOpacity(
                opacity: _showText ? 1.0 : 0.0,
                duration: const Duration(milliseconds: 800), // Yumuşak beliriş
                child: Column(
                  children: [
                    // Marka İsmi
                    const Text(
                      'SYNCO',
                      style: TextStyle(
                        color: Colors.white,
                        fontSize: 40,
                        fontWeight: FontWeight.w900,
                        letterSpacing: 5,
                        fontFamily: 'Roboto', 
                      ),
                    ),
                    const SizedBox(height: 10),
                    // Slogan
                    const Text(
                      'Rhythm is Yours',
                      style: TextStyle(
                        color: Colors.grey,
                        fontSize: 14,
                        letterSpacing: 2,
                      ),
                    ),
                    const SizedBox(height: 50),
                    // İmza
                    const Text(
                      'Massimo Lusso',
                      style: TextStyle(
                        color: Colors.white54,
                        fontSize: 12,
                        fontStyle: FontStyle.italic,
                        letterSpacing: 1,
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}