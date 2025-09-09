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
    return Container(
      width: double.infinity,
      margin: const EdgeInsets.symmetric(vertical: 8, horizontal: 0),
      constraints: const BoxConstraints(minHeight: 280, maxWidth: 400),
      padding: const EdgeInsets.symmetric(vertical: 24, horizontal: 20),
      decoration: BoxDecoration(
        color: AppColors.cardBackground,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: AppColors.borderColor),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.12),
            blurRadius: 8,
            offset: const Offset(0, 2),
          ),
        ],
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          // Price at the top
          Row(
            mainAxisAlignment: MainAxisAlignment.center,
            crossAxisAlignment: CrossAxisAlignment.end,
            children: [
              Flexible(
                child: Text(
                  price,
                  style: Theme.of(context).textTheme.headlineMedium?.copyWith(
                    color: AppColors.accent,
                    fontWeight: FontWeight.bold,
                  ),
                  overflow: TextOverflow.ellipsis,
                ),
              ),
              const SizedBox(width: 4),
              Text(
                period,
                style: AppTextStyles.bodyMedium.copyWith(color: Colors.white70),
              ),
            ],
          ),
          const SizedBox(height: 12),
          // Plan title
          Text(
            title,
            style: AppTextStyles.heading2,
            textAlign: TextAlign.center,
            maxLines: 2,
            overflow: TextOverflow.ellipsis,
          ),
          const SizedBox(height: 12),
          // List of features, each with a tick, one per line
          Column(
            crossAxisAlignment: CrossAxisAlignment.center,
            children: features.map((feature) => _planFeature(feature)).toList(),
          ),
          const SizedBox(height: 24),
          // Get Plan button wraps content
          ElevatedButton(
            style: ElevatedButton.styleFrom(
              backgroundColor: AppColors.accent,
              foregroundColor: Colors.white,
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(8),
              ),
              elevation: 0,
              padding: const EdgeInsets.symmetric(horizontal: 28, vertical: 12),
            ),
            onPressed: () => _openCheckoutWeb(amount, title),
            child: const Text(
              'Get This Plan',
              style: TextStyle(fontWeight: FontWeight.bold, fontSize: 16),
            ),
          ),
        ],
      ),
    );
  }
}
