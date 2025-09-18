import 'package:flutter/material.dart';
import '../../constants/app_theme.dart';

class GoogleAccentButton extends StatefulWidget {
  final VoidCallback onPressed;
  const GoogleAccentButton({Key? key, required this.onPressed})
    : super(key: key);

  @override
  State<GoogleAccentButton> createState() => GoogleAccentButtonState();
}

class GoogleAccentButtonState extends State<GoogleAccentButton> {
  bool _isHovering = false;

  @override
  Widget build(BuildContext context) {
    Color bgColor = _isHovering
        ? AppColors.accent.withOpacity(0.12)
        : Colors.grey[900]!;
    Color borderColor = AppColors.accent;
    Color textColor = _isHovering ? AppColors.accent : Colors.white;

    return MouseRegion(
      onEnter: (_) => setState(() => _isHovering = true),
      onExit: (_) => setState(() => _isHovering = false),
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 120),
        curve: Curves.easeInOut,
        decoration: BoxDecoration(
          color: bgColor,
          borderRadius: BorderRadius.circular(8),
          border: Border.all(color: borderColor, width: 2),
        ),
        child: Material(
          color: Colors.transparent,
          child: InkWell(
            borderRadius: BorderRadius.circular(8),
            onTap: widget.onPressed,
            child: Padding(
              padding: const EdgeInsets.symmetric(vertical: 16),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Image.asset(
                    'assets/google_logo.png',
                    height: 24,
                    width: 24,
                    errorBuilder: (context, error, stackTrace) =>
                        const Icon(Icons.login, color: Colors.white),
                  ),
                  const SizedBox(width: 12),
                  Text(
                    'Continue with Google',
                    style: TextStyle(
                      fontSize: 18,
                      color: textColor,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}
