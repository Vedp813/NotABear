import 'package:flutter/material.dart';
import '../constants/app_theme.dart';

class BacktestingScreen extends StatelessWidget {
  const BacktestingScreen({super.key});

  @override
  Widget build(BuildContext context) {
    // Simple responsive placeholder: center 'Coming soon' message
    return LayoutBuilder(
      builder: (context, constraints) {
        final isMobile = constraints.maxWidth < 600;
        return Center(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Icon(
                Icons.build_circle_outlined,
                size: isMobile ? 72 : 120,
                color: AppColors.accent,
              ),
              const SizedBox(height: 16),
              Text(
                'Backtesting',
                style: isMobile
                    ? AppTextStyles.heading2.copyWith(fontSize: 20)
                    : AppTextStyles.heading1.copyWith(fontSize: 32),
              ),
              const SizedBox(height: 12),
              Text(
                'Coming soon',
                style: TextStyle(
                  color: Colors.white.withOpacity(0.85),
                  fontSize: isMobile ? 16 : 20,
                ),
              ),
            ],
          ),
        );
      },
    );
  }
}
