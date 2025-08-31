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
      body: Column(
        children: [
          const SizedBox(height: 32),
          Text(
            'Choose Your Plan',
            style: Theme.of(context).textTheme.headlineMedium?.copyWith(
              color: Colors.white,
              fontWeight: FontWeight.bold,
            ),
            textAlign: TextAlign.center,
          ),
          const SizedBox(height: 32),
          Padding(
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
          ),
        ],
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
      margin: const EdgeInsets.symmetric(vertical: 16, horizontal: 0),
      constraints: const BoxConstraints(minWidth: 260, maxWidth: 340),
      padding: const EdgeInsets.symmetric(vertical: 32, horizontal: 24),
      decoration: BoxDecoration(
        color: Colors.grey[900],
        borderRadius: BorderRadius.circular(16),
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
            style: Theme.of(context).textTheme.titleLarge?.copyWith(
              color: Colors.white,
              fontWeight: FontWeight.bold,
            ),
            textAlign: TextAlign.center,
          ),
          const SizedBox(height: 16),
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
                style: Theme.of(
                  context,
                ).textTheme.bodyLarge?.copyWith(color: Colors.white70),
              ),
            ],
          ),
          const SizedBox(height: 24),
          ...features.map(
            (feature) => Padding(
              padding: const EdgeInsets.symmetric(vertical: 4),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Icon(Icons.check_circle, color: AppColors.accent, size: 20),
                  const SizedBox(width: 8),
                  Text(
                    feature,
                    style: Theme.of(
                      context,
                    ).textTheme.bodyLarge?.copyWith(color: Colors.white),
                  ),
                ],
              ),
            ),
          ),
          const SizedBox(height: 24),
          SizedBox(
            width: 160,
            child: ElevatedButton(
              style: ElevatedButton.styleFrom(
                backgroundColor: AppColors.accent,
                foregroundColor: Colors.white,
                padding: const EdgeInsets.symmetric(vertical: 14),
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
