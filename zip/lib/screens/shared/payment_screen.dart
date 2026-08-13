import 'package:cinexa/theme/app_theme.dart';
import 'package:cinexa/utils/payment_config.dart';
import 'package:flutter/material.dart';

class PaymentScreen extends StatelessWidget {
  // TODO: Razorpay integration will be implemented in a future billing phase.
  const PaymentScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Payment'),
      ),
      body: Center(
        child: Padding(
          padding: const EdgeInsets.all(24),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Container(
                width: 80,
                height: 80,
                decoration: BoxDecoration(
                  color: AppColors.card,
                  borderRadius: BorderRadius.circular(20),
                ),
                child: const Icon(Icons.lock_clock, size: 40, color: AppColors.accent),
              ),
              const SizedBox(height: 20),
              const Text(
                'Coming soon',
                style: TextStyle(fontSize: 30, fontWeight: FontWeight.w800),
              ),
              const SizedBox(height: 12),
              const Text(
                PaymentConfig.paymentEnabled
                    ? 'Payment processing is enabled.'
                    : 'Payments are temporarily disabled while the checkout flow is being prepared.',
                textAlign: TextAlign.center,
                style: TextStyle(color: AppColors.textSecondary),
              ),
              const SizedBox(height: 24),
              const Text(
                'This area will include invoice management, payment status, and client billing details in a future release.',
                textAlign: TextAlign.center,
                style: TextStyle(color: AppColors.textMuted),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
