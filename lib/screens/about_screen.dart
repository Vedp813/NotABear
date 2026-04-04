import 'package:flutter/material.dart';

import '../constants/app_theme.dart';
import '../main.dart' show RootRouterDelegate;

class AboutScreen extends StatelessWidget {
  const AboutScreen({super.key});

  void _goToScreens(BuildContext context) {
    final delegate = Router.of(context).routerDelegate;
    if (delegate is RootRouterDelegate) {
      delegate.goToScreens();
      return;
    }
    Navigator.of(context).pushNamed('/screens');
  }

  void _goToNews(BuildContext context) {
    final delegate = Router.of(context).routerDelegate;
    if (delegate is RootRouterDelegate) {
      delegate.goNews();
      return;
    }
    Navigator.of(context).pushNamed('/news');
  }

  void _goToLearn(BuildContext context) {
    final delegate = Router.of(context).routerDelegate;
    if (delegate is RootRouterDelegate) {
      delegate.goLearn();
      return;
    }
    Navigator.of(context).pushNamed('/learn');
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.blackBackground,
      appBar: AppBar(
        backgroundColor: AppColors.cardBackground,
        title: Text('About Notabear', style: AppTextStyles.heading2),
      ),
      body: Center(
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 900),
          child: SingleChildScrollView(
            padding: const EdgeInsets.all(20),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'About Notabear',
                  style: AppTextStyles.heading1.copyWith(color: Colors.white),
                ),
                const SizedBox(height: 12),
                Text(
                  'Notabear is a stock screener and finance intelligence platform designed to help investors discover opportunities using data-driven filters, market signals, and timely finance news.',
                  style: AppTextStyles.bodyLarge.copyWith(color: Colors.white70),
                ),
                const SizedBox(height: 20),
                _InfoCard(
                  title: 'What We Focus On',
                  body:
                      'We help users screen stocks by technical and fundamental criteria, monitor fresh market signals, and stay informed with finance and business updates in one workflow.',
                ),
                const SizedBox(height: 12),
                _InfoCard(
                  title: 'Who This Is For',
                  body:
                      'Retail investors, active traders, and learners who want practical, searchable stock screening tools with clear navigation between screeners and news research.',
                ),
                const SizedBox(height: 24),
                Wrap(
                  spacing: 12,
                  runSpacing: 12,
                  children: [
                    ElevatedButton(
                      onPressed: () => _goToScreens(context),
                      child: const Text('Explore Stock Screeners'),
                    ),
                    OutlinedButton(
                      onPressed: () => _goToNews(context),
                      child: const Text('Read Finance News'),
                    ),
                    OutlinedButton(
                      onPressed: () => _goToLearn(context),
                      child: const Text('Open Learn Center'),
                    ),
                  ],
                ),
                const SizedBox(height: 16),
                Text(
                  'Internal navigation paths:',
                  style: AppTextStyles.bodyMedium.copyWith(color: Colors.white70),
                ),
                const SizedBox(height: 4),
                Text(
                  '/screens  •  /news  •  /learn',
                  style: AppTextStyles.bodyMedium.copyWith(color: Colors.white54),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class _InfoCard extends StatelessWidget {
  final String title;
  final String body;

  const _InfoCard({required this.title, required this.body});

  @override
  Widget build(BuildContext context) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: AppColors.cardBackground,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: Colors.white12),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(title, style: AppTextStyles.heading3.copyWith(color: Colors.white)),
          const SizedBox(height: 8),
          Text(body, style: AppTextStyles.bodyMedium.copyWith(color: Colors.white70)),
        ],
      ),
    );
  }
}
