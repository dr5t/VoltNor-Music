import 'package:flutter/material.dart';
import 'package:lucide_icons/lucide_icons.dart';

class SubscriptionScreen extends StatelessWidget {
  const SubscriptionScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFF0A0A0F),
      appBar: AppBar(
        title: const Text('Subscription Plans', style: TextStyle(fontWeight: FontWeight.bold)),
        backgroundColor: Colors.transparent,
        elevation: 0,
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(24),
        child: Column(
          children: [
            const Text(
              'Choose your sound',
              style: TextStyle(
                fontSize: 32,
                fontWeight: FontWeight.bold,
                color: Colors.white,
              ),
              textAlign: TextAlign.center,
            ),
            const SizedBox(height: 8),
            Text(
              'Listen without limits on your terms.',
              style: TextStyle(
                fontSize: 16,
                color: Colors.white.withValues(alpha: 0.7),
              ),
              textAlign: TextAlign.center,
            ),
            const SizedBox(height: 32),
            _buildPlanCard(
              context,
              title: 'Premium',
              price: '\$9.99',
              period: '/month',
              isPopular: true,
              features: [
                'Ad-free music listening',
                'Download to listen offline',
                'Highest audio quality',
                'Play any song, any time',
              ],
            ),
            const SizedBox(height: 24),
            _buildPlanCard(
              context,
              title: 'Free',
              price: '\$0',
              period: '/forever',
              isPopular: false,
              features: [
                'Ad-supported listening',
                'Shuffle play only',
                'Basic audio quality',
                'Requires internet connection',
              ],
            ),
            const SizedBox(height: 48),
            const Text(
              'Plan Comparison',
              style: TextStyle(
                fontSize: 24,
                fontWeight: FontWeight.bold,
                color: Colors.white,
              ),
            ),
            const SizedBox(height: 24),
            _buildComparisonTable(context),
          ],
        ),
      ),
    );
  }

  Widget _buildPlanCard(BuildContext context, {
    required String title,
    required String price,
    required String period,
    required bool isPopular,
    required List<String> features,
  }) {
    return Container(
      decoration: BoxDecoration(
        color: const Color(0xFF161622),
        borderRadius: BorderRadius.circular(24),
        border: isPopular ? Border.all(color: const Color(0xFF7A5AF8), width: 2) : null,
        boxShadow: isPopular ? [
          BoxShadow(
            color: const Color(0xFF7A5AF8).withValues(alpha: 0.2),
            blurRadius: 20,
            offset: const Offset(0, 5),
          )
        ] : [],
      ),
      padding: const EdgeInsets.all(24),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          if (isPopular)
            Align(
              alignment: Alignment.topRight,
              child: Container(
                padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
                decoration: BoxDecoration(
                  gradient: const LinearGradient(colors: [Color(0xFF7A5AF8), Color(0xFFF94B9F)]),
                  borderRadius: BorderRadius.circular(20),
                ),
                child: const Text('MOST POPULAR', style: TextStyle(fontSize: 10, fontWeight: FontWeight.bold, color: Colors.white)),
              ),
            ),
          Text(title, style: const TextStyle(fontSize: 24, fontWeight: FontWeight.bold, color: Colors.white)),
          const SizedBox(height: 8),
          Row(
            crossAxisAlignment: CrossAxisAlignment.end,
            children: [
              Text(price, style: const TextStyle(fontSize: 36, fontWeight: FontWeight.bold, color: Colors.white)),
              Padding(
                padding: const EdgeInsets.only(bottom: 6, left: 4),
                child: Text(period, style: TextStyle(color: Colors.white.withValues(alpha: 0.7))),
              ),
            ],
          ),
          const SizedBox(height: 24),
          ...features.map((f) => Padding(
            padding: const EdgeInsets.only(bottom: 12),
            child: Row(
              children: [
                const Icon(LucideIcons.checkCircle2, color: Color(0xFFF94B9F), size: 20),
                const SizedBox(width: 12),
                Expanded(child: Text(f, style: const TextStyle(color: Colors.white))),
              ],
            ),
          )),
          const SizedBox(height: 24),
          ElevatedButton(
            onPressed: () {},
            style: ElevatedButton.styleFrom(
              backgroundColor: isPopular ? const Color(0xFF7A5AF8) : Colors.transparent,
              side: isPopular ? null : const BorderSide(color: Colors.white54),
            ),
            child: Text(isPopular ? 'Get Premium' : 'Current Plan'),
          ),
        ],
      ),
    );
  }

  Widget _buildComparisonTable(BuildContext context) {
    return Container(
      decoration: BoxDecoration(
        color: const Color(0xFF161622),
        borderRadius: BorderRadius.circular(24),
      ),
      child: Column(
        children: [
          _buildTableRow('Feature', 'Free', 'Premium', isHeader: true),
          const Divider(color: Colors.white10, height: 1),
          _buildTableRow('Ad-free music', '', 'check'),
          const Divider(color: Colors.white10, height: 1),
          _buildTableRow('Download to listen offline', '', 'check'),
          const Divider(color: Colors.white10, height: 1),
          _buildTableRow('Audio quality', 'Normal', 'High'),
          const Divider(color: Colors.white10, height: 1),
          _buildTableRow('Play any song', '', 'check'),
          const Divider(color: Colors.white10, height: 1),
          _buildTableRow('Unlimited skips', '', 'check'),
        ],
      ),
    );
  }

  Widget _buildTableRow(String feature, String free, String premium, {bool isHeader = false}) {
    return Padding(
      padding: const EdgeInsets.all(16),
      child: Row(
        children: [
          Expanded(
            flex: 2,
            child: Text(
              feature,
              style: TextStyle(
                fontWeight: isHeader ? FontWeight.bold : FontWeight.normal,
                color: isHeader ? Colors.white54 : Colors.white,
              ),
            ),
          ),
          Expanded(
            child: Center(
              child: free == 'check' 
                ? const Icon(LucideIcons.check, color: Color(0xFFF94B9F), size: 20)
                : Text(free, style: TextStyle(
                    fontWeight: isHeader ? FontWeight.bold : FontWeight.normal,
                    color: isHeader ? Colors.white54 : Colors.white70,
                  )),
            ),
          ),
          Expanded(
            child: Center(
              child: premium == 'check' 
                ? const Icon(LucideIcons.check, color: Color(0xFF7A5AF8), size: 20)
                : Text(premium, style: TextStyle(
                    fontWeight: isHeader ? FontWeight.bold : FontWeight.normal,
                    color: isHeader ? Colors.white54 : const Color(0xFF7A5AF8),
                  )),
            ),
          ),
        ],
      ),
    );
  }
}
