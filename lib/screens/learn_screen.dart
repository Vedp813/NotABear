import 'package:flutter/material.dart';

import '../constants/app_theme.dart';
import '../main.dart' show RootRouterDelegate;

class LearnScreen extends StatelessWidget {
  final String? topic;

  const LearnScreen({super.key, this.topic});

  String get _title {
    if ((topic ?? '').isEmpty) return 'Learn Stock Screening';
    return _prettyTopic(topic!);
  }

  String _prettyTopic(String value) {
    final words = value.replaceAll('-', ' ').split(' ');
    return words
        .where((w) => w.trim().isNotEmpty)
        .map((w) => w[0].toUpperCase() + w.substring(1))
        .join(' ');
  }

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

  void _goToLearnTopic(BuildContext context, String slug) {
    final delegate = Router.of(context).routerDelegate;
    if (delegate is RootRouterDelegate) {
      delegate.goLearn(slug);
      return;
    }
    Navigator.of(context).pushNamed('/learn/$slug');
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.blackBackground,
      appBar: AppBar(
        backgroundColor: AppColors.cardBackground,
        title: Text(_title, style: AppTextStyles.heading2),
      ),
      body: Center(
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 920),
          child: SingleChildScrollView(
            padding: const EdgeInsets.all(20),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  _title,
                  style: AppTextStyles.heading1.copyWith(color: Colors.white),
                ),
                const SizedBox(height: 12),
                Text(
                  'Use this learning hub to understand stock screeners, finance metrics, and practical workflows from idea discovery to news-backed validation.',
                  style: AppTextStyles.bodyLarge.copyWith(color: Colors.white70),
                ),
                const SizedBox(height: 20),
                Wrap(
                  spacing: 12,
                  runSpacing: 12,
                  children: [
                    ElevatedButton(
                      onPressed: () => _goToLearnTopic(context, 'what-is-stock-screener'),
                      child: const Text('What Is Stock Screener'),
                    ),
                    OutlinedButton(
                      onPressed: () => _goToLearnTopic(context, 'how-to-use-stock-screener'),
                      child: const Text('How To Use Stock Screener'),
                    ),
                    OutlinedButton(
                      onPressed: () => _goToLearnTopic(context, 'finance-news-for-investors'),
                      child: const Text('Finance News For Investors'),
                    ),
                  ],
                ),
                const SizedBox(height: 20),
                _LearnCard(
                  title: 'Apply What You Learn',
                  body:
                      'After reading a topic, run your ideas directly on the screener and then validate them with current finance news for better conviction.',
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
                    OutlinedButton(
                      onPressed: () => _goToNews(context),
                      child: const Text('Go To /news'),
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

class _LearnCard extends StatelessWidget {
  final String title;
  final String body;

  const _LearnCard({required this.title, required this.body});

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
