import 'dart:async';
import 'package:flutter/material.dart';
import 'homepage.dart';
import 'package:google_fonts/google_fonts.dart';

class SplashScreen extends StatefulWidget {
  const SplashScreen({super.key});

  @override
  State<SplashScreen> createState() => _SplashScreenState();
}

class _SplashScreenState extends State<SplashScreen>
    with SingleTickerProviderStateMixin {
  String? greeting;
  String? bibleVerse;

  late AnimationController _controller;
  late Animation<double> _fadeAnimation;

  @override
  void initState() {
    super.initState();
    _setGreetingAndVerse();

    _controller = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 1000),
    );

    _fadeAnimation = CurvedAnimation(parent: _controller, curve: Curves.easeIn);

    _controller.forward();

    Timer(const Duration(seconds: 4), () {
      Navigator.pushReplacement(
        context,
        PageRouteBuilder(
          transitionDuration: const Duration(milliseconds: 600),
          pageBuilder: (_, __, ___) => const HymnHomePage(),
          transitionsBuilder: (_, animation, __, child) {
            final offsetAnimation =
                Tween<Offset>(
                  begin: const Offset(0, 1),
                  end: Offset.zero,
                ).animate(
                  CurvedAnimation(
                    parent: animation,
                    curve: Curves.easeOutCubic,
                  ),
                );

            return SlideTransition(position: offsetAnimation, child: child);
          },
        ),
      );
    });
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  void _setGreetingAndVerse() {
    final now = DateTime.now();
    final weekday = now.weekday;
    final hour = now.hour;

    if ((weekday == DateTime.friday && hour >= 18) ||
        (weekday == DateTime.saturday && hour < 18)) {
      greeting = "Happy Sabbath!";
      bibleVerse =
          "“Remember the Sabbath day by keeping it holy...”\nExodus 20:8-10";
    } else if (weekday == DateTime.wednesday) {
      greeting = "Happy Midweek!";
      bibleVerse = "“Come, let us bow down in worship...”\nPsalm 95:6";
    } else {
      greeting = null;
      bibleVerse = null;
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Container(
        width: double.infinity,
        decoration: const BoxDecoration(
          gradient: LinearGradient(
            colors: [Color(0xFFF8FAFF), Color(0xFFEAF2FF)],
            begin: Alignment.topCenter,
            end: Alignment.bottomCenter,
          ),
        ),
        child: SafeArea(
          child: Center(
            child: FadeTransition(
              opacity: _fadeAnimation,
              child: Padding(
                padding: const EdgeInsets.symmetric(horizontal: 28),
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    Image.asset("assets/hymnal-logo.png", width: 140),

                    const SizedBox(height: 20),

                    if (greeting != null)
                      Text(
                        greeting!,
                        textAlign: TextAlign.center,
                        style: GoogleFonts.dancingScript(
                          fontSize: 34,
                          color: const Color(0xFF1565C0),
                        ),
                      ),

                    if (bibleVerse != null) ...[
                      const SizedBox(height: 12),
                      ConstrainedBox(
                        constraints: const BoxConstraints(maxWidth: 320),
                        child: Text(
                          bibleVerse!,
                          textAlign: TextAlign.center,
                          style: GoogleFonts.notoSerif(
                            fontSize: 15,
                            fontStyle: FontStyle.italic,
                            color: Colors.black54,
                            height: 1.5,
                          ),
                        ),
                      ),
                    ],

                    const SizedBox(height: 30),

                    const CircularProgressIndicator(
                      color: Color(0xFF1565C0),
                      strokeWidth: 2.5,
                    ),
                  ],
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}
