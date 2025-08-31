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
      'name': 'Screener App',
      'description': planName,
      'order_id': data['order_id'],
      'handler': allowInterop((response) {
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
      backgroundColor: AppColors.darkBackground,
      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(16.0),
          child: Column(
            children: [
              const SizedBox(height: 16),
              Text(
                'Choose Your Plan',
                style: Theme.of(context).textTheme.headlineMedium?.copyWith(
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
                    return Column(
                      children: [
                        _buildPlanCard(
                          context,
                          title: 'Trial Pack',
                          price: '₹ 20',
                          period: '/mo',
                          features: ['5 Queries'],
                          amount: 20,
                        ),
                        const SizedBox(height: 16),
                        _buildPlanCard(
                          context,
                          title: 'Weekly Pack',
                          price: '₹ 400',
                          period: '/mo',
                          features: ['Unlimited Queries'],
                          amount: 400,
                        ),
                        const SizedBox(height: 16),
                        _buildPlanCard(
                          context,
                          title: 'Monthly Pack',
                          price: '₹ 1200',
                          period: '/mo',
                          features: ['Unlimited Queries'],
                          amount: 1200,
                        ),
                      ],
                    );
                  } else {
                    // Desktop layout: Horizontal row
                    return Padding(
                      padding: const EdgeInsets.symmetric(horizontal: 48.0),
                      child: Row(
                        mainAxisAlignment: MainAxisAlignment.center,
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Expanded(
                            child: _buildPlanCard(
                              context,
                              title: 'Trial Pack',
                              price: '₹ 20',
                              period: '/mo',
                              features: ['5 Queries'],
                              amount: 20,
                            ),
                          ),
                          const SizedBox(width: 32),
                          Expanded(
                            child: _buildPlanCard(
                              context,
                              title: 'Weekly Pack',
                              price: '₹ 400',
                              period: '/mo',
                              features: ['Unlimited Queries'],
                              amount: 400,
                            ),
                          ),
                          const SizedBox(width: 32),
                          Expanded(
                            child: _buildPlanCard(
                              context,
                              title: 'Monthly Pack',
                              price: '₹ 1200',
                              period: '/mo',
                              features: ['Unlimited Queries'],
                              amount: 1200,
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
          Text(
            title,
            style: AppTextStyles.heading2,
            textAlign: TextAlign.center,
            maxLines: 2,
            overflow: TextOverflow.ellipsis,
          ),
          const SizedBox(height: 16),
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
          const SizedBox(height: 20),
          ...features.map(
            (feature) => Padding(
              padding: const EdgeInsets.symmetric(vertical: 4),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Icon(Icons.check_circle, color: AppColors.accent, size: 20),
                  const SizedBox(width: 8),
                  Flexible(
                    child: Text(
                      feature,
                      style: AppTextStyles.bodyLarge,
                      textAlign: TextAlign.center,
                      overflow: TextOverflow.ellipsis,
                    ),
                  ),
                ],
              ),
            ),
          ),
          const SizedBox(height: 24),
          SizedBox(
            width: double.infinity,
            height: 48,
            child: ElevatedButton(
              style: ElevatedButton.styleFrom(
                backgroundColor: AppColors.accent,
                foregroundColor: Colors.white,
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(8),
                ),
                elevation: 0,
              ),
              onPressed: () => _openCheckoutWeb(amount, title),
              child: const Text(
                'Get This Plan',
                style: TextStyle(fontWeight: FontWeight.bold, fontSize: 16),
              ),
            ),
          ),
        ],
      ),
    );
  }
}
