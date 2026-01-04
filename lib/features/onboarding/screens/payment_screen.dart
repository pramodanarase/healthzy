import 'package:flutter/material.dart';
import '../../../core/theme/app_theme.dart';
import '../../../core/constants/app_constants.dart';
import '../services/onboarding_service.dart';
import 'anamnesis_screen.dart';
import '../../dashboard/screens/dashboard_screen.dart';

/// Payment screen - Commitment gate
class PaymentScreen extends StatefulWidget {
  const PaymentScreen({super.key});

  @override
  State<PaymentScreen> createState() => _PaymentScreenState();
}

class _PaymentScreenState extends State<PaymentScreen> {
  final _onboardingService = OnboardingService();
  bool _isProcessing = false;

  Future<void> _processPayment() async {
    setState(() => _isProcessing = true);

    try {
      // Simulate payment processing
      // In production, integrate with Razorpay/Paytm/Stripe
      await Future.delayed(const Duration(seconds: 2));
      
      // Mark payment as paid
      final success = await _onboardingService.markPaymentComplete();
      
      if (!mounted) return;
      
      if (success) {
        // Navigate to Anamnesis form
        Navigator.pushReplacement(
          context,
          MaterialPageRoute(builder: (_) => const AnamnesisScreen()),
        );
      } else {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Payment processing failed. Please try again.')),
        );
      }
    } catch (e) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Error: $e')),
      );
    } finally {
      if (mounted) {
        setState(() => _isProcessing = false);
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Commitment Fee'),
      ),
      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(24),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              const SizedBox(height: 20),
              // Icon
              Icon(
                Icons.lock_outline,
                size: 80,
                color: AppTheme.primaryColor,
              ),
              const SizedBox(height: 24),
              // Title
              Text(
                'Start Your Healthzy Journey',
                style: Theme.of(context).textTheme.displaySmall,
                textAlign: TextAlign.center,
              ),
              const SizedBox(height: 16),
              // Description
              Text(
                'Pay ₹${AppConstants.commitmentFee.toInt()} to verify authenticity and unlock your personalized health coaching experience.',
                style: Theme.of(context).textTheme.bodyLarge,
                textAlign: TextAlign.center,
              ),
              const SizedBox(height: 32),
              // Benefits Card
              Card(
                child: Padding(
                  padding: const EdgeInsets.all(20),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        'What you get:',
                        style: Theme.of(context).textTheme.titleLarge,
                      ),
                      const SizedBox(height: 16),
                      _buildBenefit(Icons.person, 'Personalized coaching'),
                      _buildBenefit(Icons.calendar_today, 'Weekly meal & exercise plans'),
                      _buildBenefit(Icons.track_changes, 'Daily progress tracking'),
                      _buildBenefit(Icons.chat, 'Direct chat with your coach'),
                      _buildBenefit(Icons.support, '24/7 support & guidance'),
                    ],
                  ),
                ),
              ),
              const SizedBox(height: 32),
              // Payment Button
              ElevatedButton(
                onPressed: _isProcessing ? null : _processPayment,
                style: ElevatedButton.styleFrom(
                  padding: const EdgeInsets.symmetric(vertical: 16),
                ),
                child: _isProcessing
                    ? const SizedBox(
                        height: 20,
                        width: 20,
                        child: CircularProgressIndicator(strokeWidth: 2),
                      )
                    : Text('Pay ₹${AppConstants.commitmentFee.toInt()}'),
              ),
              const SizedBox(height: 16),
              Text(
                'Secure payment powered by Razorpay',
                style: Theme.of(context).textTheme.bodySmall,
                textAlign: TextAlign.center,
              ),
              const SizedBox(height: 20),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildBenefit(IconData icon, String text) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 12),
      child: Row(
        children: [
          Icon(icon, color: AppTheme.primaryColor, size: 20),
          const SizedBox(width: 12),
          Expanded(child: Text(text)),
        ],
      ),
    );
  }
}

