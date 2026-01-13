import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:share_plus/share_plus.dart';
import '../../domain/entities/quote.dart';

class QuoteDetailPage extends StatelessWidget {
  final Quote quote;

  const QuoteDetailPage({
    super.key,
    required this.quote,
  });

  void _shareQuote() {
    Share.share('${quote.content}\n\n— ${quote.author}');
  }

  void _copyQuote(BuildContext context) {
    Clipboard.setData(ClipboardData(text: '${quote.content}\n\n— ${quote.author}'));
    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(content: Text('Quote copied to clipboard!')),
    );
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    return Scaffold(
      appBar: AppBar(
        title: const Text('Quote'),
        actions: [
          IconButton(
            icon: const Icon(Icons.copy),
            onPressed: () => _copyQuote(context),
            tooltip: 'Copy quote',
          ),
          IconButton(
            icon: const Icon(Icons.share),
            onPressed: _shareQuote,
            tooltip: 'Share quote',
          ),
        ],
      ),
      body: SafeArea(
        child: Padding(
          padding: const EdgeInsets.all(24.0),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            crossAxisAlignment: CrossAxisAlignment.center,
            children: [
              Icon(
                Icons.format_quote,
                size: 60,
                color: theme.colorScheme.primary.withOpacity(0.3),
              ),
              const SizedBox(height: 32),
              Text(
                quote.content,
                style: theme.textTheme.displayMedium?.copyWith(
                  height: 1.6,
                  fontStyle: FontStyle.italic,
                ),
                textAlign: TextAlign.center,
              ),
              const SizedBox(height: 32),
              Text(
                '— ${quote.author}',
                style: theme.textTheme.bodyLarge?.copyWith(
                  fontWeight: FontWeight.w600,
                ),
                textAlign: TextAlign.center,
              ),
              const SizedBox(height: 48),
              Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  ElevatedButton.icon(
                    onPressed: () => _copyQuote(context),
                    icon: const Icon(Icons.copy),
                    label: const Text('Copy'),
                  ),
                  const SizedBox(width: 16),
                  ElevatedButton.icon(
                    onPressed: _shareQuote,
                    icon: const Icon(Icons.share),
                    label: const Text('Share'),
                  ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }
}
