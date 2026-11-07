import 'package:flutter/material.dart';

class TermsConditionsScreen extends StatelessWidget {
  const TermsConditionsScreen({super.key});

  static const Color primaryGreen = Color(0xFF0B6E5D);
  static const Color gold = Color(0xFFF2C14E);
  static const Color background = Color(0xFFF7F9F7);
  static const Color textColor = Color(0xFF263238);
  static const Color subtitleColor = Color(0xFF607D8B);

  static const List<String> paymentTerms = [
    'Bodmas Education provides Basic, Premium and NRI service packages.',
    'The Basic Package fee is strictly non-refundable once the payment is successfully completed.',
    'Premium and NRI package fees are refundable only as per the official refund policy and applicable conditions.',
    'Please review the package features, benefits and pricing before making payment.',
    'Payment must be completed in advance to activate counselling or other educational services.',
    'Services will begin only after successful payment confirmation.',
    'Applicable taxes, including GST, will be charged as per government regulations.',
    'Incomplete, delayed or failed payments may result in cancellation or non-activation of services.',
    'Your information may be processed for payment verification and service-related records.',
    'You confirm that the information provided by you is accurate to the best of your knowledge.',
  ];

  static const List<String> admissionTerms = [
    'Information provided during registration will be used for admission guidance and academic counselling.',
    'Bodmas Education does not guarantee admission to any specific institution or course.',
    'Final admission and seat allocation depend on entrance examination scores, eligibility criteria, seat availability and the decisions of the respective college, university or counselling authority.',
    'Students are responsible for providing correct information and valid documents.',
  ];

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: background,
      appBar: AppBar(
        title: const Text(
          'Terms & Conditions',
        ),
      ),
      body: SafeArea(
        child: ListView(
          padding: const EdgeInsets.all(16),
          children: [
            // Header
            Container(
              padding: const EdgeInsets.all(17),
              decoration: BoxDecoration(
                gradient: const LinearGradient(
                  colors: [
                    primaryGreen,
                    Color(0xFF0B6E5D),
                  ],
                  begin: Alignment.topLeft,
                  end: Alignment.bottomRight,
                ),
                borderRadius: BorderRadius.circular(16),
              ),
              child: const Row(
                children: [
                  Icon(
                    Icons.gavel_rounded,
                    size: 30,
                    color: Colors.white,
                  ),
                  SizedBox(width: 13),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          'Terms of Service',
                          style: TextStyle(
                            color: Colors.white,
                            fontSize: 17,
                            fontWeight: FontWeight.w800,
                          ),
                        ),
                        SizedBox(height: 4),
                        Text(
                          'Please read the following conditions carefully.',
                          style: TextStyle(
                            color: Colors.white,
                            fontSize: 12,
                            height: 1.4,
                          ),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),

            const SizedBox(height: 16),

            _buildSection(
              icon: Icons.payments_outlined,
              title: 'Payment & Refund Policy',
              children: [
                for (int i = 0; i < paymentTerms.length; i++)
                  _buildTerm(i + 1, paymentTerms[i]),
              ],
            ),

            const SizedBox(height: 12),

            _buildSection(
              icon: Icons.school_outlined,
              title: 'Admission Disclaimer',
              children: [
                for (int i = 0; i < admissionTerms.length; i++)
                  _buildTerm(i + 1, admissionTerms[i]),
              ],
            ),

            const SizedBox(height: 12),

            _buildSection(
              icon: Icons.verified_user_outlined,
              title: 'Student Declaration',
              children: const [
                Text(
                  'By purchasing a service, you acknowledge that you have '
                      'read and understood the applicable payment terms, refund '
                      'conditions and service limitations.',
                  style: TextStyle(
                    fontSize: 13,
                    height: 1.6,
                    color: subtitleColor,
                  ),
                ),
                SizedBox(height: 10),
                Text(
                  'You agree to provide accurate information and understand '
                      'that admission decisions are made by the respective '
                      'institutions and counselling authorities.',
                  style: TextStyle(
                    fontSize: 13,
                    height: 1.6,
                    color: subtitleColor,
                  ),
                ),
              ],
            ),

            const SizedBox(height: 16),

            Container(
              padding: const EdgeInsets.all(13),
              decoration: BoxDecoration(
                color: gold.withValues(alpha: 0.16),
                borderRadius: BorderRadius.circular(12),
                border: Border.all(
                  color: gold.withValues(alpha: 0.55),
                ),
              ),
              child: const Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Icon(
                    Icons.info_outline_rounded,
                    color: Color(0xFF9A7100),
                    size: 20,
                  ),
                  SizedBox(width: 10),
                  Expanded(
                    child: Text(
                      'Please refer to the official Bodmas Education '
                          'policies for the complete and currently applicable '
                          'terms and refund conditions.',
                      style: TextStyle(
                        fontSize: 12,
                        height: 1.5,
                        color: textColor,
                      ),
                    ),
                  ),
                ],
              ),
            ),

            const SizedBox(height: 20),

            const Center(
              child: Text(
                'Bodmas Education Services',
                style: TextStyle(
                  fontSize: 11,
                  fontWeight: FontWeight.w700,
                  color: subtitleColor,
                ),
              ),
            ),

            const SizedBox(height: 10),
          ],
        ),
      ),
    );
  }

  Widget _buildSection({
    required IconData icon,
    required String title,
    required List<Widget> children,
  }) {
    return Container(
      padding: const EdgeInsets.all(15),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(14),
        border: Border.all(
          color: const Color(0xFFE6ECE6),
        ),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Container(
                height: 35,
                width: 35,
                decoration: BoxDecoration(
                  color: const Color(0xFFEAF6EB),
                  borderRadius: BorderRadius.circular(10),
                ),
                child: Icon(
                  icon,
                  size: 19,
                  color: primaryGreen,
                ),
              ),
              const SizedBox(width: 10),
              Expanded(
                child: Text(
                  title,
                  style: const TextStyle(
                    fontSize: 14,
                    fontWeight: FontWeight.w800,
                    color: textColor,
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 14),
          const Divider(height: 1, color: Color(0xFFEDF1ED)),
          const SizedBox(height: 12),
          ...children,
        ],
      ),
    );
  }

  Widget _buildTerm(int number, String text) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 12),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Container(
            height: 22,
            width: 22,
            alignment: Alignment.center,
            decoration: BoxDecoration(
              color: gold.withValues(alpha: 0.22),
              borderRadius: BorderRadius.circular(7),
            ),
            child: Text(
              '$number',
              style: const TextStyle(
                color: Color(0xFF876400),
                fontSize: 11,
                fontWeight: FontWeight.w800,
              ),
            ),
          ),
          const SizedBox(width: 10),
          Expanded(
            child: Text(
              text,
              style: const TextStyle(
                fontSize: 12.5,
                height: 1.55,
                color: subtitleColor,
              ),
            ),
          ),
        ],
      ),
    );
  }
}