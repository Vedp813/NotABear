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

  String get _topicSlug => (topic ?? '').trim();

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

  // Removed: News tab discontinued
  // void _goToNews(BuildContext context) {
    // final delegate = Router.of(context).routerDelegate;
    // if (delegate is RootRouterDelegate) {
      // delegate.goNews();
      // return;
    // }
    // Navigator.of(context).pushNamed('/news');
  // }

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
    final isTopicPage = _topicSlug.isNotEmpty;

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
                  title: 'Learn Hub Purpose',
                  body:
                      'This section is built as a crawlable educational area for stock screener users, investors, and market learners. It explains core concepts, practical filter usage, risk context, and how to connect screen-based ideas with finance news developments.',
                ),
                const SizedBox(height: 12),
                _LearnCard(
                  title: 'Stock Screener Basics',
                  body:
                      'A stock screener helps you filter large lists of stocks by specific criteria such as price trend, growth, profitability, valuation, volatility, and volume behavior. Instead of manually checking every symbol, a screener gives a focused list of candidates that match your strategy.',
                ),
                const SizedBox(height: 12),
                _LearnCard(
                  title: 'Finance Metrics That Matter',
                  body:
                      'Different strategies rely on different metrics. Fundamental workflows may emphasize earnings quality, margins, debt profile, return ratios, and valuation ranges. Technical workflows may prioritize momentum, trend strength, relative movement, and price-volume confirmation. A strong process often combines both perspectives.',
                ),
                const SizedBox(height: 12),
                _LearnCard(
                  title: 'Apply What You Learn',
                  body:
                      'After reading a topic, run your ideas directly on the screener and then validate them with current finance news for better conviction.',
                ),
                const SizedBox(height: 12),
                _LearnCard(
                  title: 'How To Move From Learning To Execution',
                  body:
                      'Start with a clear objective, for example finding fundamentally healthy companies with improving trend behavior. Apply relevant filters in /screens, review resulting companies, and then validate with /news to identify whether recent updates support or contradict your thesis. Repeat this process regularly to improve discipline.',
                ),
                const SizedBox(height: 12),
                _LearnCard(
                  title: isTopicPage ? 'Deep Dive: $_title' : 'Topic Deep Dives',
                  body: isTopicPage
                      ? 'This topic page focuses on $_title and is intended to be indexed as a dedicated educational route. It provides context, practical use cases, and internal pathways to /screens and /news so readers can apply concepts immediately.'
                      : 'Open a topic-specific route such as /learn/what-is-stock-screener or /learn/how-to-use-stock-screener for focused content. Topic pages support better crawling and stronger topical relevance for education-related finance queries.',
                ),
                const SizedBox(height: 20),
                Text(
                  'Frequently Asked Questions',
                  style: AppTextStyles.heading3.copyWith(color: Colors.white),
                ),
                const SizedBox(height: 10),
                _LearnCard(
                  title: 'How often should I run a stock screener?',
                  body:
                      'The right cadence depends on your timeframe. Traders often scan daily or weekly, while longer-term investors may run structured screens weekly or monthly and review major finance updates in between.',
                ),
                const SizedBox(height: 10),
                _LearnCard(
                  title: 'Should I trust only screener output?',
                  body:
                      'No. Screener output is a starting point, not a final decision. Always validate with context from business performance, balance-sheet quality, management updates, and relevant market or sector news.',
                ),
                const SizedBox(height: 10),
                _LearnCard(
                  title: 'What is the best workflow on Notabear?',
                  body:
                      'Use /learn to understand methods, /screens to generate candidates, and /news to confirm current developments. This loop helps convert broad market data into practical, repeatable research decisions.',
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
                  ],
                ),
                const SizedBox(height: 10),
                Text(
                  'Internal navigation paths: /learn  •  /learn/what-is-stock-screener  •  /learn/how-to-use-stock-screener  •  /screens  •  /news',
                  style: AppTextStyles.bodySmall.copyWith(color: Colors.white54),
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
