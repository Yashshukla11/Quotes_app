import 'package:flutter/material.dart';
import '../widgets/primary_button.dart';

class OnboardingPage extends StatelessWidget {
  final VoidCallback onGetStarted;

  const OnboardingPage({
    super.key,
    required this.onGetStarted,
  });

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    
    return Scaffold(
      body: SafeArea(
        child: Padding(
          padding: const EdgeInsets.all(24.0),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              const Spacer(),
              Icon(
                Icons.format_quote,
                size: 100,
                color: theme.colorScheme.primary,
              ),
              const SizedBox(height: 32),
              Text(
                'Daily Quote',
                style: theme.textTheme.displayLarge,
                textAlign: TextAlign.center,
              ),
              const SizedBox(height: 16),
              Text(
                'Discover inspiring quotes every day.\nSave your favorites and share them with the world.',
                style: theme.textTheme.bodyLarge?.copyWith(
                  color: theme.textTheme.bodyMedium?.color,
                ),
                textAlign: TextAlign.center,
              ),
              const Spacer(),
              PrimaryButton(
                text: 'Get Started',
                onPressed: onGetStarted,
              ),
              const SizedBox(height: 32),
            ],
          ),
        ),
      ),
    );
  }
}
