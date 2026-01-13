import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import '../../../../core/di/injection_container.dart' as di;
import '../../domain/entities/quote.dart';
import '../bloc/quotes_bloc.dart';
import '../bloc/quotes_event.dart';
import '../bloc/quotes_state.dart';

class CategoryQuotesPage extends StatelessWidget {
  final String category;
  final String categoryName;
  final Color categoryColor;

  const CategoryQuotesPage({
    super.key,
    required this.category,
    required this.categoryName,
    required this.categoryColor,
  });

  @override
  Widget build(BuildContext context) {
    return BlocProvider(
      create: (context) => di.sl<QuotesBloc>()
        ..add(LoadCategoryQuotes(category))
        ..add(TrackCategoryInteraction(category)),
      child: Scaffold(
        appBar: AppBar(
          title: Text('$categoryName Quotes'),
          backgroundColor: categoryColor,
          foregroundColor: Colors.white,
        ),
        body: BlocBuilder<QuotesBloc, QuotesState>(
          builder: (context, state) {
            if (state is QuotesLoading) {
              return const Center(child: CircularProgressIndicator());
            }

            if (state is QuotesError) {
              return Center(
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    const Icon(Icons.error_outline, size: 48, color: Colors.red),
                    const SizedBox(height: 16),
                    Text(
                      state.message,
                      style: const TextStyle(fontSize: 16),
                      textAlign: TextAlign.center,
                    ),
                    const SizedBox(height: 16),
                    ElevatedButton(
                      onPressed: () {
                        context.read<QuotesBloc>().add(LoadCategoryQuotes(category));
                      },
                      child: const Text('Retry'),
                    ),
                  ],
                ),
              );
            }

            if (state is CategoryQuotesLoaded) {
              if (state.quotes.isEmpty) {
                return Center(
                  child: Column(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      const Icon(Icons.sentiment_dissatisfied, size: 48),
                      const SizedBox(height: 16),
                      const Text('No quotes found for this category'),
                      const SizedBox(height: 16),
                      ElevatedButton(
                        onPressed: () {
                          context.read<QuotesBloc>().add(LoadCategoryQuotes(category));
                        },
                        child: const Text('Retry'),
                      ),
                    ],
                  ),
                );
              }

              return RefreshIndicator(
                onRefresh: () async {
                  context.read<QuotesBloc>().add(LoadCategoryQuotes(category));
                  await Future.delayed(const Duration(seconds: 2));
                },
                child: ListView.builder(
                  padding: const EdgeInsets.all(16),
                  itemCount: state.quotes.length,
                  itemBuilder: (context, index) {
                    final quote = state.quotes[index];
                    return Padding(
                      padding: const EdgeInsets.only(bottom: 16),
                      child: _CategoryQuoteCard(
                        quote: quote,
                        categoryColor: categoryColor,
                      ),
                    );
                  },
                ),
              );
            }

            return const SizedBox();
          },
        ),
      ),
    );
  }
}

class _CategoryQuoteCard extends StatefulWidget {
  final Quote quote;
  final Color categoryColor;

  const _CategoryQuoteCard({
    required this.quote,
    required this.categoryColor,
  });

  @override
  State<_CategoryQuoteCard> createState() => _CategoryQuoteCardState();
}

class _CategoryQuoteCardState extends State<_CategoryQuoteCard> {
  bool _isFavorited = false;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    return Card(
      elevation: 2,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(16),
        side: BorderSide(color: widget.categoryColor.withOpacity(0.3), width: 2),
      ),
      child: Padding(
        padding: const EdgeInsets.all(20),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Expanded(
                  child: Text(
                    widget.quote.content,
                    style: theme.textTheme.bodyLarge?.copyWith(
                      fontSize: 16,
                      height: 1.5,
                    ),
                  ),
                ),
                IconButton(
                  icon: Icon(
                    _isFavorited ? Icons.favorite : Icons.favorite_border,
                    color: _isFavorited ? Colors.red : Colors.grey,
                  ),
                  onPressed: () {
                    setState(() {
                      _isFavorited = !_isFavorited;
                    });
                    context.read<QuotesBloc>().add(
                          SaveFavoriteQuote(widget.quote),
                        );
                    ScaffoldMessenger.of(context).showSnackBar(
                      const SnackBar(
                        content: Text('Quote added to favorites!'),
                        duration: Duration(seconds: 1),
                      ),
                    );
                  },
                ),
              ],
            ),
            const SizedBox(height: 12),
            Row(
              children: [
                Container(
                  width: 4,
                  height: 20,
                  decoration: BoxDecoration(
                    color: widget.categoryColor,
                    borderRadius: BorderRadius.circular(2),
                  ),
                ),
                const SizedBox(width: 8),
                Expanded(
                  child: Text(
                    '— ${widget.quote.author}',
                    style: theme.textTheme.bodyMedium?.copyWith(
                      fontStyle: FontStyle.italic,
                      color: Colors.grey[600],
                    ),
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}
