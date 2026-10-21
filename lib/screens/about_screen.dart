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

  // Removed: News tab discontinued
  // void _goToNews(BuildContext context) {
    // final delegate = Router.of(context).routerDelegate;
    // if (delegate is RootRouterDelegate) {
      // delegate.goNews();
      // return;
    // }
    // Navigator.of(context).pushNamed('/news');
  // }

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
                const SizedBox(height: 24),
                Text(
                  'Quick Navigation',
                  style: AppTextStyles.heading3.copyWith(color: Colors.white),
                ),
                const SizedBox(height: 10),
                Wrap(
                  spacing: 12,
                  runSpacing: 12,
                  children: [
                    ElevatedButton(
                      onPressed: () => _goToScreens(context),
                      child: const Text('Explore Stock Screeners'),
                    ),
                    // Removed: News tab discontinued
                    // OutlinedButton(
                      // onPressed: () => _goToNews(context),
                      // child: const Text('Read Finance News'),
                    // ),
                    OutlinedButton(
                      onPressed: () => _goToLearn(context),
                      child: const Text('Open Learn Center'),
                    ),
                  ],
                ),
                const SizedBox(height: 22),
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
                const SizedBox(height: 12),
                _InfoCard(
                  title: 'Why Stock Screener + Finance News Together',
                  body:
                      'A stock screener can surface candidates quickly, but informed decisions require context. Notabear combines stock screening, finance headlines, and market signals so investors can move from idea discovery to validation without switching tools. This integrated workflow improves speed, consistency, and research quality for practical investing and trading.',
                ),
                const SizedBox(height: 12),
                _InfoCard(
                  title: 'How Notabear Improves Navigation for Research',
                  body:
                      'Notabear is structured around clear user paths: start from thematic screeners, inspect detailed screen pages, read relevant finance news, and return to screen results for refinement. Strong internal linking across /screens, /news, and /learn helps both users and search engines understand page relationships and topic authority.',
                ),
                const SizedBox(height: 12),
                _InfoCard(
                  title: 'Our Core SEO Topics',
                  body:
                      'Stock screener, finance news, market signals, investing education, technical analysis, and fundamental analysis are core topics across this website. We publish crawlable route pages and static metadata so search engines can discover content beyond the homepage and index actionable finance-focused pages.',
                ),
                const SizedBox(height: 12),
                _InfoCard(
                  title: 'How to Use Notabear Effectively',
                  body:
                      'Step 1: Explore /screens to discover ideas using pre-built and searchable filters. Step 2: Open finance updates in /news to understand event-driven context. Step 3: Use /learn for method explanations and screening workflow tutorials. Step 4: Refine your screens and monitor updates regularly for better consistency.',
                ),
                const SizedBox(height: 20),
                Text(
                  'Frequently Asked Questions',
                  style: AppTextStyles.heading3.copyWith(color: Colors.white),
                ),
                const SizedBox(height: 10),
                _InfoCard(
                  title: 'What is Notabear?',
                  body:
                      'Notabear is a finance platform built around stock screener workflows, market signals, and finance news. It helps users discover opportunities faster and review ideas with better context.',
                ),
                const SizedBox(height: 10),
                _InfoCard(
                  title: 'Is this only for advanced traders?',
                  body:
                      'No. The platform is designed for both beginners and advanced users. Beginners can start from guided themes and learn pages, while experienced users can move quickly through screeners and market updates.',
                ),
                const SizedBox(height: 10),
                _InfoCard(
                  title: 'Where should I start if I am new?',
                  body:
                      'Start with /learn to understand stock screener basics, then visit /screens to run practical filters, and finally read /news for supporting context before taking any decision.',
                ),
                const SizedBox(height: 20),
                Text(
                  'Internal navigation paths:',
                  style: AppTextStyles.bodyMedium.copyWith(color: Colors.white70),
                ),
                const SizedBox(height: 4),
                Text(
                  '/screens  •  /news  •  /learn  •  /about',
                  style: AppTextStyles.bodyMedium.copyWith(color: Colors.white54),
                ),
                const SizedBox(height: 12),
                Wrap(
                  spacing: 12,
                  runSpacing: 12,
                  children: [
                    ElevatedButton(
                      onPressed: () => _goToScreens(context),
                      child: const Text('Go To /screens'),
                    ),
                    // Removed: News tab discontinued
                    // OutlinedButton(
                      // onPressed: () => _goToNews(context),
                      // child: const Text('Go To /news'),
                    // ),
                    OutlinedButton(
                      onPressed: () => _goToLearn(context),
                      child: const Text('Go To /learn'),
                    ),
                  ],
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
