import 'package:flutter/material.dart';
import '../utils/app_colors.dart';

class FeaturesSection extends StatelessWidget {
  const FeaturesSection({super.key});

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(vertical: 80, horizontal: 20),
      child: Column(
        children: [
          // Section Header
          Text(
            'Why Shop With Us?',
            style: Theme.of(context).textTheme.headlineMedium?.copyWith(
                  fontWeight: FontWeight.bold,
                  color: AppColors.textPrimary,
                ),
            textAlign: TextAlign.center,
          ),
          const SizedBox(height: 16),
          Text(
            'We provide the best shopping experience with quality products and excellent service',
            style: Theme.of(context).textTheme.bodyLarge?.copyWith(
                  color: AppColors.textSecondary,
                ),
            textAlign: TextAlign.center,
          ),
          const SizedBox(height: 60),

          // Features Grid
          GridView.count(
            shrinkWrap: true,
            physics: const NeverScrollableScrollPhysics(),
            crossAxisCount: 3,
            crossAxisSpacing: 32,
            mainAxisSpacing: 32,
            childAspectRatio: 1.2,
            children: [
              _buildFeatureCard(
                icon: Icons.local_shipping,
                title: 'Fast Shipping',
                description:
                    'Free shipping on orders over \$50. Get your products in 2-3 business days.',
                color: AppColors.primary,
              ),
              _buildFeatureCard(
                icon: Icons.security,
                title: 'Secure Shopping',
                description:
                    'Your data is protected with bank-level security and encryption.',
                color: AppColors.secondary,
              ),
              _buildFeatureCard(
                icon: Icons.verified,
                title: 'Quality Guaranteed',
                description:
                    'All products are quality tested and come with satisfaction guarantee.',
                color: AppColors.accent,
              ),
              _buildFeatureCard(
                icon: Icons.assignment_return,
                title: 'Easy Returns',
                description:
                    '30-day return policy. No questions asked, hassle-free returns.',
                color: AppColors.info,
              ),
              _buildFeatureCard(
                icon: Icons.support_agent,
                title: '24/7 Support',
                description:
                    'Our customer service team is available around the clock to help you.',
                color: AppColors.success,
              ),
              _buildFeatureCard(
                icon: Icons.payment,
                title: 'Multiple Payment',
                description:
                    'Pay with credit card, PayPal, Apple Pay, or Google Pay.',
                color: AppColors.warning,
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildFeatureCard({
    required IconData icon,
    required String title,
    required String description,
    required Color color,
  }) {
    return Container(
      padding: const EdgeInsets.all(24),
      decoration: BoxDecoration(
        color: AppColors.white,
        borderRadius: BorderRadius.circular(20),
        border: Border.all(
          color: AppColors.border,
          width: 1,
        ),
        boxShadow: const [
          BoxShadow(
            color: AppColors.shadowLight,
            blurRadius: 20,
            offset: Offset(0, 8),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Icon
          Container(
            width: 56,
            height: 56,
            decoration: BoxDecoration(
              color: color.withOpacity(0.1),
              borderRadius: BorderRadius.circular(16),
            ),
            child: Icon(
              icon,
              color: color,
              size: 28,
            ),
          ),

          const SizedBox(height: 20),

          // Title
          Text(
            title,
            style: const TextStyle(
              fontSize: 18,
              fontWeight: FontWeight.bold,
              color: AppColors.textPrimary,
            ),
          ),

          const SizedBox(height: 8),

          // Description
          Text(
            description,
            style: const TextStyle(
              fontSize: 14,
              color: AppColors.textSecondary,
              height: 1.5,
            ),
          ),
        ],
      ),
    );
  }
}
