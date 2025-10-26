import 'package:flutter/material.dart';
import '../constants/app_theme.dart';

class LegalSupportScreen extends StatelessWidget {
  const LegalSupportScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.blackBackground,
      appBar: AppBar(
        backgroundColor: AppColors.cardBackground,
        title: Text('Legal & Support', style: AppTextStyles.heading2),
        leading: IconButton(
          icon: const Icon(Icons.arrow_back, color: Colors.white),
          onPressed: () => Navigator.pop(context),
        ),
        elevation: 0,
      ),
      body: LayoutBuilder(
        builder: (context, constraints) {
          final isMobile = constraints.maxWidth < 600;
          final horizontalPadding = isMobile ? 12.0 : 0.0;
          return SingleChildScrollView(
            padding: EdgeInsets.symmetric(
              horizontal: horizontalPadding,
              vertical: 32,
            ),
            child: Center(
              child: ConstrainedBox(
                constraints: const BoxConstraints(maxWidth: 700),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      children: [
                        Container(
                          decoration: BoxDecoration(
                            color: AppColors.accent.withOpacity(0.12),
                            borderRadius: BorderRadius.circular(12),
                          ),
                          padding: const EdgeInsets.all(12),
                          child: const Icon(
                            Icons.gavel,
                            color: AppColors.accent,
                            size: 36,
                          ),
                        ),
                        const SizedBox(width: 16),
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: const [
                              SelectableText(
                                'Notabear – Legal & Support',
                                style: TextStyle(
                                  fontSize: 28,
                                  fontWeight: FontWeight.bold,
                                  color: Colors.white,
                                ),
                              ),
                              SizedBox(height: 4),
                              SelectableText(
                                'Effective Date: 08/09/2025',
                                style: TextStyle(
                                  fontWeight: FontWeight.bold,
                                  color: Colors.white70,
                                  fontSize: 15,
                                ),
                              ),
                            ],
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 24),
                    _cardSection([
                      SelectableText(
                        'Welcome to Notabear! This page consolidates all legal, policy, and support information regarding your use of our services. Please read carefully.',
                        style: TextStyle(fontSize: 16, color: Colors.white),
                      ),
                    ]),
                    const SizedBox(height: 28),
                    _cardSection([
                      _sectionTitle('1. Contact Us'),
                      const SizedBox(height: 8),
                      Row(
                        children: [
                          const Icon(
                            Icons.email,
                            color: AppColors.accent,
                            size: 22,
                          ),
                          const SizedBox(width: 8),
                          SelectableText(
                            'ai.dalalstreet@gmail.com',
                            style: TextStyle(
                              color: AppColors.accent,
                              fontSize: 17,
                            ),
                          ),
                        ],
                      ),
                    ]),
                    const SizedBox(height: 28),
                    _cardSection([
                      _sectionTitle('2. Privacy Policy'),
                      const SizedBox(height: 8),
                      _subsectionTitle(
                        'Notabear values your privacy. This Privacy Policy explains how we collect, use, and protect your information.',
                      ),
                      const SizedBox(height: 12),
                      _subsectionTitle('Information We Collect'),
                      _bulletList([
                        'When you sign in using Google OAuth2, we receive limited information from your Google account:',
                        'Name',
                        'Email address',
                        'Profile picture (if available)',
                        'We do not request or store your Google password.',
                      ]),
                      const SizedBox(height: 12),
                      _subsectionTitle('How We Use Your Information'),
                      _bulletList([
                        'Create and manage your account',
                        'Enable secure login via Google OAuth2',
                        'Communicate updates or important notices',
                        'We do not sell or share your personal information for marketing purposes.',
                      ]),
                      const SizedBox(height: 12),
                      _subsectionTitle('Data Storage & Security'),
                      _bulletList([
                        'Your data is stored securely in our database.',
                        'We implement reasonable measures to protect your information.',
                      ]),
                      const SizedBox(height: 12),
                      _subsectionTitle('Sharing of Information'),
                      _bulletList([
                        'We may share information only to:',
                        'Comply with legal obligations',
                        'Protect our users and platform',
                        'Work with trusted service providers (e.g., cloud hosting)',
                      ]),
                      const SizedBox(height: 12),
                      _subsectionTitle('Your Choices'),
                      _bulletList([
                        'Revoke Notabear’s access via Google Account settings.',
                        'Delete your account by contacting ai.dalalstreet@gmail.com.',
                      ]),
                      const SizedBox(height: 12),
                      _subsectionTitle('Children’s Privacy'),
                      Text(
                        'Our services are not directed at children under 13.',
                        style: TextStyle(color: Colors.white),
                      ),
                      const SizedBox(height: 12),
                      _subsectionTitle('Changes to Policy'),
                      Text(
                        'We may update this Privacy Policy and will post the effective date on this page.',
                        style: TextStyle(color: Colors.white),
                      ),
                    ]),
                    const SizedBox(height: 28),
                    _cardSection([
                      _sectionTitle('3. Terms of Service'),
                      const SizedBox(height: 8),
                      _bulletList([
                        'By using Notabear, you agree to the following Terms:',
                        'Eligibility: You must be at least 13 years old.',
                        'Account Registration:',
                        '  - Sign in via Google OAuth2',
                        '  - Provide accurate information from your Google account',
                        '  - Maintain confidentiality of your account',
                        'Use of Services:',
                        '  - Use the service lawfully',
                        '  - Do not interfere with servers or networks',
                        '  - Notabear may suspend or terminate accounts violating these Terms',
                        'Intellectual Property: All content and software are owned by Notabear or our licensors. You may not copy or distribute content without permission.',
                        'Third-Party Services: You must comply with the terms of third-party services used by Notabear (e.g., Google OAuth2).',
                        'Limitation of Liability: Notabear is provided “as is.” We are not responsible for indirect, incidental, or consequential damages.',
                        'Termination: You may delete your account at any time. Notabear may terminate accounts for policy violations.',
                        'Changes to Terms: Updated Terms will be posted here; continued use constitutes acceptance.',
                        'Governing Law: These Terms are governed by the laws of [Insert Jurisdiction].',
                      ]),
                    ]),
                    const SizedBox(height: 28),
                    _cardSection([
                      _sectionTitle('4. Refund & Cancellation Policy'),
                      const SizedBox(height: 8),
                      _bulletList([
                        'Refund requests must be submitted within 16–30 days of the original purchase.',
                        'After submitting a refund request, it will take us 16–30 days to process and complete the request.',
                        'To request a refund, please contact us at ai.dalalstreet@gmail.com.',
                        'Notabear reserves the right to deny refunds for services that have already been used or for requests submitted outside the specified timeframe.',
                      ]),
                    ]),
                    const SizedBox(height: 28),
                    _cardSection([
                      _sectionTitle('5. Help & Policies'),
                      const SizedBox(height: 8),
                      _bulletList([
                        'Legal & Support: Contact us for any legal or account-related queries.',
                        'Policies: Includes Privacy Policy, Terms of Service, Refund & Cancellation.',
                        'Support & Legal: For questions regarding compliance, security, or account issues, reach out to ai.dalalstreet@gmail.com.',
                      ]),
                    ]),
                    const SizedBox(height: 32),
                  ],
                ),
              ),
            ),
          );
        },
      ),
    );
  }
}

Widget _sectionTitle(String text) => Padding(
  padding: const EdgeInsets.only(bottom: 2),
  child: SelectableText(
    text,
    style: const TextStyle(
      fontSize: 20,
      fontWeight: FontWeight.bold,
      color: AppColors.accent,
    ),
  ),
);

Widget _subsectionTitle(String text) => Padding(
  padding: const EdgeInsets.only(top: 4, bottom: 2),
  child: SelectableText(
    text,
    style: const TextStyle(
      fontSize: 16,
      fontWeight: FontWeight.bold,
      color: Colors.white,
    ),
  ),
);

Widget _bulletList(List<String> items) => Column(
  crossAxisAlignment: CrossAxisAlignment.start,
  children: items.map((item) {
    final isIndented = item.trim().startsWith('- ');
    final display = isIndented ? item.trim().substring(2) : item;
    return Padding(
      padding: EdgeInsets.only(left: isIndented ? 24 : 0, bottom: 4),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          SelectableText(
            '• ',
            style: TextStyle(color: AppColors.accent, fontSize: 16),
          ),
          Expanded(
            child: SelectableText(
              display,
              style: TextStyle(color: Colors.white, fontSize: 16),
            ),
          ),
        ],
      ),
    );
  }).toList(),
);

Widget _cardSection(List<Widget> children) => Container(
  width: double.infinity,
  margin: const EdgeInsets.symmetric(vertical: 0),
  padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 20),
  decoration: BoxDecoration(
    color: AppColors.cardBackground.withOpacity(0.98),
    borderRadius: BorderRadius.circular(14),
    boxShadow: [
      BoxShadow(
        color: Colors.black.withOpacity(0.10),
        blurRadius: 8,
        offset: const Offset(0, 2),
      ),
    ],
    border: Border.all(color: AppColors.accent.withOpacity(0.13)),
  ),
  child: Column(
    crossAxisAlignment: CrossAxisAlignment.start,
    children: [...children],
  ),
);

// Email hyperlink widget
