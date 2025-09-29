import 'package:flutter/material.dart';

class AppLoadingScreen extends StatelessWidget {
  final String? message;
  const AppLoadingScreen({this.message, super.key});

  @override
  Widget build(BuildContext context) {
    return Container(
      color: const Color(0xFF181818),
      alignment: Alignment.center,
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          // Bear mascot in suit, centered
          Image.asset('assets/Logo.png', width: 120, height: 120),
          const SizedBox(height: 36),
          // App name and tagline, centered, white, larger font
          const Text(
            'Notabear: Your wealth-hunting bear',
            style: TextStyle(
              color: Colors.white,
              fontSize: 24,
              fontWeight: FontWeight.w400,
              fontFamily: 'Georgia', // Use a classic serif for a premium feel
              letterSpacing: 0.2,
            ),
            textAlign: TextAlign.center,
          ),
          const SizedBox(height: 48),
          // Circular progress indicator, larger size
          SizedBox(
            width: 60,
            height: 60,
            child: CircularProgressIndicator(
              strokeWidth: 6,
              valueColor: AlwaysStoppedAnimation<Color>(Color(0xFF2196F3)), // blue accent
              backgroundColor: Colors.white24,
            ),
          ),
        ],
      ),
    );
  }
}
