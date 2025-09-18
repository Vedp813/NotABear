import 'package:flutter/material.dart';
import '../../widgets/learning_card.dart';
import '../../constants/app_theme.dart';

class LearningDetailScreen extends StatelessWidget {
  final LearningCardData data;
  const LearningDetailScreen({super.key, required this.data});

  Color _riskColor(String risk) {
    switch (risk.toLowerCase()) {
      case 'low':
        return AppColors.success;
      case 'medium':
        return AppColors.warning;
      case 'high':
        return AppColors.error;
      default:
        return AppColors.textTertiary;
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.darkBackground,
      appBar: AppBar(
        backgroundColor: AppColors.cardBackground,
        title: Text(data.stockName, style: AppTextStyles.heading2),
        iconTheme: const IconThemeData(color: Colors.white),
      ),
      body: Center(
        child: SingleChildScrollView(
          child: Padding(
            padding: const EdgeInsets.all(32.0),
            child: Container(
              constraints: const BoxConstraints(maxWidth: 600),
              decoration: BoxDecoration(
                color: AppColors.cardBackground,
                borderRadius: BorderRadius.circular(20),
                boxShadow: [
                  BoxShadow(
                    color: Colors.black.withOpacity(0.15),
                    blurRadius: 8,
                    offset: const Offset(0, 2),
                  ),
                ],
              ),
              padding: const EdgeInsets.all(28),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Center(
                    child: ClipRRect(
                      borderRadius: BorderRadius.circular(14),
                      child: Image.network(
                        data.imageUrl,
                        width: 120,
                        height: 120,
                        fit: BoxFit.cover,
                        errorBuilder: (context, error, stackTrace) => Container(
                          width: 120,
                          height: 120,
                          color: AppColors.surfaceColor,
                          child: const Icon(
                            Icons.image,
                            color: Colors.white38,
                            size: 50,
                          ),
                        ),
                      ),
                    ),
                  ),
                  const SizedBox(height: 24),
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Text(data.stockName, style: AppTextStyles.heading2),
                      Text(data.stockTicker, style: AppTextStyles.bodyMedium),
                    ],
                  ),
                  const SizedBox(height: 18),
                  Row(
                    children: [
                      _DetailBox(label: 'Entry Range', value: data.entryRange),
                      const SizedBox(width: 12),
                      _DetailBox(label: 'Exit Range', value: data.exitRange),
                    ],
                  ),
                  const SizedBox(height: 12),
                  Row(
                    children: [
                      _DetailBox(label: 'Stop Loss', value: data.stopLoss),
                      const SizedBox(width: 12),
                      Container(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 12,
                          vertical: 6,
                        ),
                        decoration: BoxDecoration(
                          color: _riskColor(data.risk).withOpacity(0.15),
                          borderRadius: BorderRadius.circular(8),
                        ),
                        child: Row(
                          children: [
                            Icon(
                              Icons.warning,
                              color: _riskColor(data.risk),
                              size: 18,
                            ),
                            const SizedBox(width: 6),
                            Text('Risk: ', style: AppTextStyles.bodySmall),
                            Text(
                              data.risk,
                              style: AppTextStyles.bodySmall.copyWith(
                                color: _riskColor(data.risk),
                                fontWeight: FontWeight.bold,
                              ),
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 16),
                  Row(
                    children: [
                      Text(
                        'Conviction Level: ',
                        style: AppTextStyles.bodyMedium,
                      ),
                      Expanded(
                        child: Padding(
                          padding: const EdgeInsets.symmetric(horizontal: 8),
                          child: LinearProgressIndicator(
                            value: data.convictionLevel / 100.0,
                            minHeight: 10,
                            backgroundColor: AppColors.surfaceColor,
                            valueColor: AlwaysStoppedAnimation<Color>(
                              AppColors.accent,
                            ),
                          ),
                        ),
                      ),
                      Text(
                        '${data.convictionLevel}%',
                        style: AppTextStyles.bodySmall,
                      ),
                    ],
                  ),
                  const SizedBox(height: 18),
                  Row(
                    children: [
                      _DetailBox(label: 'Timeframe', value: data.timeframe),
                      const SizedBox(width: 12),
                      _DetailBox(label: 'Profit Made', value: data.profitMade),
                    ],
                  ),
                  const SizedBox(height: 24),
                  Text('Theory:', style: AppTextStyles.heading3),
                  const SizedBox(height: 6),
                  Text(data.theory, style: AppTextStyles.bodyMedium),
                  const SizedBox(height: 18),
                  Text('Live Commentary:', style: AppTextStyles.heading3),
                  const SizedBox(height: 6),
                  Text(data.liveCommentary, style: AppTextStyles.bodyMedium),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}

class _DetailBox extends StatelessWidget {
  final String label;
  final String value;
  const _DetailBox({required this.label, required this.value});

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
      decoration: BoxDecoration(
        color: AppColors.surfaceColor,
        borderRadius: BorderRadius.circular(8),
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
