import 'package:flutter/material.dart';
import '../../widgets/learning_card.dart';
import 'learning_detail_screen.dart';
import '../../constants/app_theme.dart';

class LearningScreen extends StatelessWidget {
  const LearningScreen({super.key});

  @override
  Widget build(BuildContext context) {
    // Example data
    final List<LearningCardData> allCards = [
      LearningCardData(
        imageUrl: 'https://cryptologos.cc/logos/bitcoin-btc-logo.png',
        stockName: 'Bitcoin',
        stockTicker: 'BTC',
        entryRange: '60,000 - 62,000',
        exitRange: '70,000 - 75,000',
        stopLoss: '58,000',
        risk: 'High',
        convictionLevel: 90,
        timeframe: '1W',
        theory:
            'Final ascent before the great reset. Watch for resistance at 75k.',
        liveCommentary: 'Strong uptrend, but volatility expected.',
        profitMade: '+12%',
        isActive: true,
      ),
      LearningCardData(
        imageUrl: 'https://cryptologos.cc/logos/ethereum-eth-logo.png',
        stockName: 'Ethereum',
        stockTicker: 'ETH',
        entryRange: '3,000 - 3,200',
        exitRange: '3,800 - 4,000',
        stopLoss: '2,900',
        risk: 'Medium',
        convictionLevel: 75,
        timeframe: '1M',
        theory: 'Breakout from head and shoulders pattern.',
        liveCommentary: 'Momentum building, watch for new ATH.',
        profitMade: '+8%',
        isActive: true,
      ),
      LearningCardData(
        imageUrl: 'https://cryptologos.cc/logos/gold-gold-logo.png',
        stockName: 'Gold',
        stockTicker: 'XAUUSD',
        entryRange: '1,900 - 2,000',
        exitRange: '2,200 - 2,300',
        stopLoss: '1,850',
        risk: 'Low',
        convictionLevel: 60,
        timeframe: '3M',
        theory: 'Corrective phase, consolidation in channel.',
        liveCommentary: 'Awaiting breakout for next move.',
        profitMade: '+3%',
        isActive: false,
      ),
    ];

    final activeCards = allCards.where((c) => c.isActive).toList();
    final inactiveCards = allCards.where((c) => !c.isActive).toList();

    return Scaffold(
      backgroundColor: AppColors.darkBackground,
      body: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 24),
        child: SingleChildScrollView(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text('Active', style: AppTextStyles.heading1),
              const SizedBox(height: 16),
              _LearningGrid(cards: activeCards),
              const SizedBox(height: 32),
              Text('Inactive', style: AppTextStyles.heading1),
              const SizedBox(height: 16),
              _LearningGrid(cards: inactiveCards),
            ],
          ),
        ),
      ),
    );
  }
}

class _LearningGrid extends StatelessWidget {
  final List<LearningCardData> cards;
  const _LearningGrid({required this.cards});

  @override
  Widget build(BuildContext context) {
    if (cards.isEmpty) {
      return Padding(
        padding: const EdgeInsets.symmetric(vertical: 24),
        child: Text('No items', style: AppTextStyles.bodyMedium),
      );
    }
    return GridView.builder(
      shrinkWrap: true,
      physics: const NeverScrollableScrollPhysics(),
      gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
        crossAxisCount: 3,
        crossAxisSpacing: 20,
        mainAxisSpacing: 20,
        childAspectRatio: 1.7, // Increased height
      ),
      itemCount: cards.length,
      itemBuilder: (context, idx) => GestureDetector(
        onTap: () {
          Navigator.of(context).push(
            MaterialPageRoute(
              builder: (_) => LearningDetailScreen(data: cards[idx]),
            ),
          );
        },
        child: LearningCard(data: cards[idx]),
      ),
    );
  }
}
