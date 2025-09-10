import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:screener/config.dart';
import '../constants/app_theme.dart';
import 'dart:convert';
import '../provider/auth_provider.dart';
import 'dart:html';
import 'dart:js' as js;
import 'package:js/js.dart';

class PaymentsScreen extends StatefulWidget {
  const PaymentsScreen({super.key});

  @override
  State<PaymentsScreen> createState() => _PaymentsScreenState();
}

class _PaymentsScreenState extends State<PaymentsScreen> {
  // Helper widget for plan features with tick
  Widget _planFeature(String text) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 4),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.center,
        crossAxisAlignment: CrossAxisAlignment.start,
        mainAxisSize: MainAxisSize.max,
        children: [
          Icon(Icons.check_circle, color: AppColors.accent, size: 20),
          const SizedBox(width: 8),
          Flexible(
            child: Text(
              text,
              style: AppTextStyles.bodyLarge,
              textAlign: TextAlign.center,
              maxLines: null,
              softWrap: true,
              overflow: TextOverflow.visible,
            ),
          ),
        ],
      ),
    );
  }

  bool _isLoading = false;
  Future<void> _openCheckoutWeb(int amount, String planName) async {
    final authProvider = Provider.of<AuthProviderSignIn>(
      context,
      listen: false,
    );
    String? token = authProvider.idToken;
    final headers = <String, String>{'Content-Type': 'application/json'};
    if (token != null && token.isNotEmpty) {
      headers['Authorization'] = 'Bearer $token';
    }
    final response = await HttpRequest.request(
      '$baseUrl/api/v1/payments/create-order',
      method: 'POST',
      sendData: jsonEncode({
        'amount': amount,
        'receipt': 'test_receipt_${DateTime.now().millisecondsSinceEpoch}',
      }),
      requestHeaders: headers,
    );
    final data = jsonDecode(response.responseText!);

    // Use the key from backend or fallback to your test key
    final razorpayKey = data['key'] ?? 'rzp_test_XidzC4i83Alevs';

    final options = {
      'key': razorpayKey,
      'amount': data['amount'],
      'currency': data['currency'] ?? 'INR',
      'name': 'Notabear',
      'description': planName,
      'order_id': data['order_id'],
      'handler': allowInterop((response) async {
        if (mounted) setState(() => _isLoading = true);
        // Wait for the backend to update and fetch the new expiry date
        await authProvider.fetchUserInfoAndPreferredColumns(baseUrl: baseUrl);
        // Optionally, you can add a small delay to ensure backend propagation
        // await Future.delayed(const Duration(seconds: 1));
        if (mounted) setState(() => _isLoading = false);
        // Optionally, show a success message after loading
        window.alert(
          'Payment successful! Payment ID: ' + response.razorpay_payment_id,
        );
        print('Full response: ' + response.toString());
      }),
      'prefill': {
        'name': authProvider.displayName ?? 'User',
        'email': authProvider.email ?? 'user@example.com',
        'contact': '9999999999',
      },
      'theme': {'color': '#3399cc'},
    };

    // Create Razorpay instance and open popup
    final razorpay = js.context.callMethod('Razorpay', [
      js.JsObject.jsify(options),
    ]);
    razorpay.callMethod('open');
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.blackBackground,
      body: SafeArea(
        child: _isLoading
            ? const Center(
                child: CircularProgressIndicator(color: AppColors.accent),
              )
            : SingleChildScrollView(
                padding: const EdgeInsets.all(16.0),
                child: Column(
                  children: [
                    const SizedBox(height: 16),
                    Text(
                      'Choose Your Plan',
                      style: Theme.of(context).textTheme.headlineMedium
                          ?.copyWith(
                            color: Colors.white,
                            fontWeight: FontWeight.bold,
                          ),
                      textAlign: TextAlign.center,
                    ),
                    const SizedBox(height: 32),
                    LayoutBuilder(
                      builder: (context, constraints) {
                        final isMobile = constraints.maxWidth < 800;

                        if (isMobile) {
                          // Mobile layout: Stack cards vertically
                          final planFeatures = [
                            'Unlimited queries',
                            'Analyse stocks',
                            'Screen stocks',
                            'Lock in today — new amazing features could raise the price soon 😉',
                          ];
                          return Column(
                            children: [
                              _buildPlanCard(
                                context,
                                title: 'Monthly Unlimited',
                                price: '₹ 399',
                                period: '/mo',
                                features: planFeatures,
                                amount: 399,
                              ),
                              const SizedBox(height: 16),
                              _buildPlanCard(
                                context,
                                title: 'Yearly Unlimited',
                                price: '₹ 3999',
                                period: '/yr',
                                features: planFeatures,
                                amount: 3999,
                              ),
                            ],
                          );
                        } else {
                          // Desktop layout: Horizontal row
                          final planFeatures = [
                            'Unlimited queries',
                            'Analyse stocks',
                            'Screen stocks',
                            'Lock in today — new amazing features could raise the price soon 😉',
                          ];
                          return Padding(
                            padding: const EdgeInsets.symmetric(
                              horizontal: 48.0,
                            ),
                            child: Row(
                              mainAxisAlignment: MainAxisAlignment.center,
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Expanded(
                                  child: _buildPlanCard(
                                    context,
                                    title: 'Monthly Unlimited',
                                    price: '₹ 399',
                                    period: '/mo',
                                    features: planFeatures,
                                    amount: 399,
                                  ),
                                ),
                                const SizedBox(width: 32),
                                Expanded(
                                  child: _buildPlanCard(
                                    context,
                                    title: 'Yearly Unlimited',
                                    price: '₹ 3999',
                                    period: '/yr',
                                    features: planFeatures,
                                    amount: 3999,
                                  ),
                                ),
                              ],
                            ),
                          );
                        }
                      },
                    ),
                    const SizedBox(height: 32),
                  ],
                ),
              ),
      ),
    );
  }

  Widget _buildPlanCard(
    BuildContext context, {
    required String title,
    required String price,
    required String period,
    required List<String> features,
    required int amount,
  }) {
    if (title.toLowerCase().contains('year')) {
      return LayoutBuilder(
        builder: (context, constraints) {
          final isMobile = constraints.maxWidth < 400;
          return Container(
            width: double.infinity,
            margin: const EdgeInsets.symmetric(vertical: 12, horizontal: 0),
            constraints: const BoxConstraints(minHeight: 370, maxWidth: 420),
            padding: const EdgeInsets.symmetric(vertical: 28, horizontal: 24),
            decoration: BoxDecoration(
              color: AppColors.cardBackground,
              borderRadius: BorderRadius.circular(20),
              border: Border.all(
                color: AppColors.accent.withOpacity(0.18),
                width: 2,
              ),
              boxShadow: [
                BoxShadow(
                  color: Colors.black.withOpacity(0.16),
                  blurRadius: 16,
                  offset: const Offset(0, 4),
                ),
              ],
            ),
            child: Stack(
              children: [
                Column(
                  mainAxisSize: MainAxisSize.max,
                  mainAxisAlignment: MainAxisAlignment.start,
                  crossAxisAlignment: CrossAxisAlignment.center,
                  children: [
                    const SizedBox(height: 8),
                    if (isMobile)
                      Padding(
                        padding: const EdgeInsets.only(bottom: 10),
                        child: Container(
                          padding: const EdgeInsets.symmetric(
                            horizontal: 13,
                            vertical: 5,
                          ),
                          decoration: BoxDecoration(
                            gradient: LinearGradient(
                              colors: [
                                AppColors.accent,
                                AppColors.accent.withOpacity(0.85),
                              ],
                              begin: Alignment.topLeft,
                              end: Alignment.bottomRight,
                            ),
                            borderRadius: BorderRadius.circular(16),
                            boxShadow: [
                              BoxShadow(
                                color: AppColors.accent.withOpacity(0.18),
                                blurRadius: 7,
                                offset: const Offset(0, 2),
                              ),
                            ],
                            border: Border.all(
                              color: Colors.white.withOpacity(0.10),
                              width: 1,
                            ),
                          ),
                          child: Row(
                            mainAxisSize: MainAxisSize.min,
                            children: const [
                              Icon(
                                Icons.local_offer_rounded,
                                color: Colors.white,
                                size: 15,
                              ),
                              SizedBox(width: 5),
                              Text(
                                '16% OFF',
                                style: TextStyle(
                                  color: Colors.white,
                                  fontWeight: FontWeight.w800,
                                  fontSize: 13.5,
                                  letterSpacing: 0.8,
                                  shadows: [
                                    Shadow(
                                      color: Colors.black26,
                                      blurRadius: 1.5,
                                      offset: Offset(0, 1),
                                    ),
                                  ],
                                ),
                              ),
                            ],
                          ),
                        ),
                      ),
                    // Price section centered
                    Column(
                      children: [
                        Row(
                          mainAxisAlignment: MainAxisAlignment.center,
                          crossAxisAlignment: CrossAxisAlignment.end,
                          children: [
                            Text(
                              '₹ 4788',
                              style: Theme.of(context).textTheme.titleLarge
                                  ?.copyWith(
                                    color: Colors.white70,
                                    fontWeight: FontWeight.w500,
                                    decoration: TextDecoration.lineThrough,
                                    fontSize: 20,
                                  ),
                            ),
                            const SizedBox(width: 10),
                            Text(
                              '₹ 3999',
                              style: Theme.of(context).textTheme.headlineMedium
                                  ?.copyWith(
                                    color: AppColors.accent,
                                    fontWeight: FontWeight.bold,
                                    fontSize: 32,
                                  ),
                            ),
                            const SizedBox(width: 4),
                            Text(
                              period,
                              style: AppTextStyles.bodyMedium.copyWith(
                                color: Colors.white70,
                              ),
                            ),
                          ],
                        ),
                        const SizedBox(height: 12),
                      ],
                    ),
                    const SizedBox(height: 16),
                    // Plan title
                    Text(
                      title,
                      style: AppTextStyles.heading2.copyWith(
                        fontSize: 22,
                        fontWeight: FontWeight.w700,
                      ),
                      textAlign: TextAlign.center,
                      maxLines: 2,
                      overflow: TextOverflow.ellipsis,
                    ),
                    const SizedBox(height: 16),
                    // List of features, each with a tick, one per line
                    Column(
                      crossAxisAlignment: CrossAxisAlignment.center,
                      children: features
                          .map((feature) => _planFeature(feature))
                          .toList(),
                    ),
                    const SizedBox(height: 28),
                    // Get Plan button wraps content
                    SizedBox(
                      width: double.infinity,
                      child: ElevatedButton(
                        style: ElevatedButton.styleFrom(
                          backgroundColor: AppColors.accent,
                          foregroundColor: Colors.white,
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(10),
                          ),
                          elevation: 0,
                          padding: const EdgeInsets.symmetric(
                            horizontal: 28,
                            vertical: 16,
                          ),
                          textStyle: const TextStyle(
                            fontWeight: FontWeight.bold,
                            fontSize: 17,
                          ),
                        ),
                        onPressed: () => _openCheckoutWeb(amount, title),
                        child: const Text('Get This Plan'),
                      ),
                    ),
                  ],
                ),
                // Top right badge inside the card for desktop
                if (!isMobile)
                  Positioned(
                    top: 0,
                    right: 0,
                    child: Container(
                      margin: const EdgeInsets.only(top: 8, right: 8),
                      padding: const EdgeInsets.symmetric(
                        horizontal: 13,
                        vertical: 5,
                      ),
                      decoration: BoxDecoration(
                        gradient: LinearGradient(
                          colors: [
                            AppColors.accent,
                            AppColors.accent.withOpacity(0.85),
                          ],
                          begin: Alignment.topLeft,
                          end: Alignment.bottomRight,
                        ),
                        borderRadius: BorderRadius.circular(16),
                        boxShadow: [
                          BoxShadow(
                            color: AppColors.accent.withOpacity(0.18),
                            blurRadius: 7,
                            offset: const Offset(0, 2),
                          ),
                        ],
                        border: Border.all(
                          color: Colors.white.withOpacity(0.10),
                          width: 1,
                        ),
                      ),
                      child: Row(
                        mainAxisSize: MainAxisSize.min,
                        children: const [
                          Icon(
                            Icons.local_offer_rounded,
                            color: Colors.white,
                            size: 15,
                          ),
                          SizedBox(width: 5),
                          Text(
                            '16%+ OFF',
                            style: TextStyle(
                              color: Colors.white,
                              fontWeight: FontWeight.w800,
                              fontSize: 13.5,
                              letterSpacing: 0.8,
                              shadows: [
                                Shadow(
                                  color: Colors.black26,
                                  blurRadius: 1.5,
                                  offset: Offset(0, 1),
                                ),
                              ],
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
              ],
            ),
          );
        },
      );
    } else {
      return Container(
        width: double.infinity,
        margin: const EdgeInsets.symmetric(vertical: 12, horizontal: 0),
        constraints: const BoxConstraints(minHeight: 370, maxWidth: 420),
        padding: const EdgeInsets.symmetric(vertical: 28, horizontal: 24),
        decoration: BoxDecoration(
          color: AppColors.cardBackground,
          borderRadius: BorderRadius.circular(20),
          border: Border.all(
            color: AppColors.accent.withOpacity(0.18),
            width: 2,
          ),
          boxShadow: [
            BoxShadow(
              color: Colors.black.withOpacity(0.16),
              blurRadius: 16,
              offset: const Offset(0, 4),
            ),
          ],
        ),
        child: Column(
          mainAxisSize: MainAxisSize.max,
          mainAxisAlignment: MainAxisAlignment.start,
          crossAxisAlignment: CrossAxisAlignment.center,
          children: [
            const SizedBox(height: 8),
            Row(
              mainAxisAlignment: MainAxisAlignment.center,
              crossAxisAlignment: CrossAxisAlignment.end,
              children: [
                Text(
                  price,
                  style: Theme.of(context).textTheme.headlineMedium?.copyWith(
                    color: AppColors.accent,
                    fontWeight: FontWeight.bold,
                  ),
                ),
                const SizedBox(width: 4),
                Text(
                  period,
                  style: AppTextStyles.bodyMedium.copyWith(
                    color: Colors.white70,
                  ),
                ),
              ],
            ),
            const SizedBox(height: 16),
            Text(
              title,
              style: AppTextStyles.heading2.copyWith(
                fontSize: 22,
                fontWeight: FontWeight.w700,
              ),
              textAlign: TextAlign.center,
              maxLines: 2,
              overflow: TextOverflow.ellipsis,
            ),
            const SizedBox(height: 16),
            Column(
              crossAxisAlignment: CrossAxisAlignment.center,
              children: features
                  .map((feature) => _planFeature(feature))
                  .toList(),
            ),
            const SizedBox(height: 28),
            SizedBox(
              width: double.infinity,
              child: ElevatedButton(
                style: ElevatedButton.styleFrom(
                  backgroundColor: AppColors.accent,
                  foregroundColor: Colors.white,
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(10),
                  ),
                  elevation: 0,
                  padding: const EdgeInsets.symmetric(
                    horizontal: 28,
                    vertical: 16,
                  ),
                  textStyle: const TextStyle(
                    fontWeight: FontWeight.bold,
                    fontSize: 17,
                  ),
                ),
                onPressed: () => _openCheckoutWeb(amount, title),
                child: const Text('Get This Plan'),
              ),
            ),
          ],
        ),
      );
    }
  }
}
