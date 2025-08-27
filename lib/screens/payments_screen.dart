import 'package:flutter/material.dart';
import '../constants/app_theme.dart';
import '../widgets/top_nav_bar.dart';

class PaymentsScreen extends StatelessWidget {
  const PaymentsScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.darkBackground,
      body: Center(
        child: Text(
          'Payments info will be shown here.',
          style: AppTextStyles.bodyLarge,
        ),
      ),
    );
  }
}
