import 'package:flutter/material.dart';
import '../constants/app_theme.dart';

class LearningCardData {
  final String imageUrl;
  final String stockName;
  final String stockTicker;
  final String entryRange;
  final String exitRange;
  final String stopLoss;
  final String risk; // 'Low', 'Medium', 'High'
  final int convictionLevel; // 0-100
  final String timeframe;
  final String theory;
  final String liveCommentary;
  final String profitMade;
  final bool isActive;

  LearningCardData({
    required this.imageUrl,
    required this.stockName,
    required this.stockTicker,
    required this.entryRange,
    required this.exitRange,
    required this.stopLoss,
    required this.risk,
    required this.convictionLevel,
    required this.timeframe,
    required this.theory,
    required this.liveCommentary,
    required this.profitMade,
    required this.isActive,
  });
}

class LearningCard extends StatelessWidget {
  final LearningCardData data;
  const LearningCard({super.key, required this.data});

  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: BoxDecoration(
        color: AppColors.cardBackground,
        borderRadius: BorderRadius.circular(16),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.15),
            blurRadius: 8,
            offset: const Offset(0, 2),
          ),
        ],
      ),
      padding: const EdgeInsets.all(20),
      child: Column(
        mainAxisAlignment: MainAxisAlignment.start,
        crossAxisAlignment: CrossAxisAlignment.center,
        children: [
          ClipRRect(
            borderRadius: BorderRadius.circular(12),
            child: Image.network(
              data.imageUrl,
              width: 90,
              height: 90,
              fit: BoxFit.cover,
              errorBuilder: (context, error, stackTrace) => Container(
                width: 90,
                height: 90,
                color: AppColors.surfaceColor,
                child: const Icon(Icons.image, color: Colors.white38, size: 40),
              ),
            ),
          ),
          const SizedBox(height: 18),
          SingleChildScrollView(
            scrollDirection: Axis.horizontal,
            child: Row(
              mainAxisAlignment: MainAxisAlignment.center,
              crossAxisAlignment: CrossAxisAlignment.center,
              children: [
                Text(data.stockName, style: AppTextStyles.heading3),
                const SizedBox(width: 14),
                Text(data.stockTicker, style: AppTextStyles.bodySmall),
                const SizedBox(width: 14),
                _RangeBox(label: 'Entry', value: data.entryRange),
                const SizedBox(width: 8),
                _RangeBox(label: 'Exit', value: data.exitRange),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _RangeBox extends StatelessWidget {
  final String label;
  final String value;
  const _RangeBox({required this.label, required this.value});

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
      decoration: BoxDecoration(
        color: AppColors.surfaceColor,
        borderRadius: BorderRadius.circular(6),
      ),
      child: Row(
        children: [
          Text(
            '$label: ',
            style: AppTextStyles.bodySmall.copyWith(
              fontWeight: FontWeight.bold,
            ),
          ),
          Text(value, style: AppTextStyles.bodySmall),
        ],
      ),
    );
  }
}
