import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import '../../../../core/constants/app_constants.dart';
import '../../../../core/di/injection_container.dart' as di;
import '../../domain/entities/quote.dart';
import '../bloc/quotes_bloc.dart';
import '../bloc/quotes_event.dart';
import '../bloc/quotes_state.dart';
import '../widgets/quote_card.dart';
import '../widgets/primary_button.dart';
import 'quote_detail_page.dart';
import 'category_quotes_page.dart';

class HomePage extends StatefulWidget {
  const HomePage({super.key});

  @override
  State<HomePage> createState() => _HomePageState();
}

class _HomePageState extends State<HomePage> {
  final QuotesBloc _quoteOfTheDayBloc = di.sl<QuotesBloc>();
  final QuotesBloc _suggestedQuotesBloc = di.sl<QuotesBloc>();

  @override
  void initState() {
    super.initState();
    // Fetch initial quote
    _quoteOfTheDayBloc.add(const FetchRandomQuote());
    // Fetch suggested quotes
    _suggestedQuotesBloc.add(const LoadSuggestedQuotes());
  }

  @override
  void dispose() {
    _quoteOfTheDayBloc.close();
    _suggestedQuotesBloc.close();
    super.dispose();
  }

  void _navigateToCategoryPage(Map<String, dynamic> category) {
    Navigator.push(
      context,
      MaterialPageRoute(
        builder: (context) => CategoryQuotesPage(
          category: category['id'],
          categoryName: category['name'],
          categoryColor: Color(category['color']),
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Daily Quote'),
      ),
      body: RefreshIndicator(
        onRefresh: () async {
          _quoteOfTheDayBloc.add(const FetchRandomQuote());
          _suggestedQuotesBloc.add(const LoadSuggestedQuotes());
          await Future.delayed(const Duration(seconds: 1));
        },
        child: SingleChildScrollView(
          physics: const AlwaysScrollableScrollPhysics(),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // Quote of the Day Section (Isolated)
              _QuoteOfTheDaySection(bloc: _quoteOfTheDayBloc),

              const Divider(thickness: 1),

              // Categories Section
              _CategoriesSection(onCategoryTap: _navigateToCategoryPage),

              const Divider(thickness: 1),

              // Suggested Quotes Section
              _SuggestedQuotesSection(bloc: _suggestedQuotesBloc),

              const SizedBox(height: 24),
            ],
          ),
        ),
      ),
    );
  }
}

// Quote of the Day Section - Isolated Widget
class _QuoteOfTheDaySection extends StatelessWidget {
  final QuotesBloc bloc;

  const _QuoteOfTheDaySection({required this.bloc});

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    return BlocBuilder<QuotesBloc, QuotesState>(
      bloc: bloc,
      builder: (context, state) {
        if (state is QuotesLoading) {
          return const Padding(
            padding: EdgeInsets.all(16),
            child: Center(
              child: CircularProgressIndicator(),
            ),
          );
        }

        if (state is QuotesError) {
          return Padding(
            padding: const EdgeInsets.all(16),
            child: Column(
              children: [
                Icon(
                  Icons.error_outline,
                  size: 64,
                  color: theme.colorScheme.error,
                ),
                const SizedBox(height: 16),
                Text(
                  state.message,
                  style: theme.textTheme.bodyLarge,
                  textAlign: TextAlign.center,
                ),
                const SizedBox(height: 24),
                PrimaryButton(
                  text: 'Retry',
                  onPressed: () => bloc.add(const FetchRandomQuote()),
                ),
              ],
            ),
          );
        }

        if (state is QuoteLoaded) {
          return Padding(
            padding: const EdgeInsets.all(16),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  '✨ Quote of the Day',
                  style: theme.textTheme.titleLarge?.copyWith(
                    fontWeight: FontWeight.bold,
                  ),
                ),
                const SizedBox(height: 16),
                QuoteCard(
                  quote: state.quote,
                  isFavorite: state.isFavorite,
                  onFavoriteTap: () {
                    bloc.add(SaveFavoriteQuote(state.quote));
                    ScaffoldMessenger.of(context).showSnackBar(
                      const SnackBar(content: Text('Quote saved to favorites!')),
                    );
                  },
                  onTap: () {
                    Navigator.push(
                      context,
                      MaterialPageRoute(
                        builder: (context) => QuoteDetailPage(quote: state.quote),
                      ),
                    );
                  },
                ),
                const SizedBox(height: 16),
                Center(
                  child: PrimaryButton(
                    text: 'New Quote',
                    onPressed: () => bloc.add(const FetchRandomQuote()),
                  ),
                ),
              ],
            ),
          );
        }

        return const Padding(
          padding: EdgeInsets.all(16),
          child: Center(child: Text('No quote available')),
        );
      },
    );
  }
}

// Categories Section - Isolated Widget
class _CategoriesSection extends StatelessWidget {
  final Function(Map<String, dynamic>) onCategoryTap;

  const _CategoriesSection({required this.onCategoryTap});

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    return Padding(
      padding: const EdgeInsets.all(16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            '🎯 Browse by Category',
            style: theme.textTheme.titleLarge?.copyWith(
              fontWeight: FontWeight.bold,
            ),
          ),
          const SizedBox(height: 16),
          GridView.builder(
            shrinkWrap: true,
            physics: const NeverScrollableScrollPhysics(),
            gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
              crossAxisCount: 2,
              childAspectRatio: 2.5,
              crossAxisSpacing: 12,
              mainAxisSpacing: 12,
            ),
            itemCount: AppConstants.quoteCategories.length,
            itemBuilder: (context, index) {
              final category = AppConstants.quoteCategories[index];
              return _CategoryCard(
                category: category,
                onTap: () => onCategoryTap(category),
              );
            },
          ),
        ],
      ),
    );
  }
}

// Suggested Quotes Section - Isolated Widget
class _SuggestedQuotesSection extends StatelessWidget {
  final QuotesBloc bloc;

  const _SuggestedQuotesSection({required this.bloc});

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    return BlocBuilder<QuotesBloc, QuotesState>(
      bloc: bloc,
      builder: (context, state) {
        return Padding(
          padding: const EdgeInsets.all(16),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  Text(
                    '💡 Suggested For You',
                    style: theme.textTheme.titleLarge?.copyWith(
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                  const Spacer(),
                  TextButton(
                    onPressed: () => bloc.add(const LoadSuggestedQuotes()),
                    child: const Text('Refresh'),
                  ),
                ],
              ),
              const SizedBox(height: 8),
              Text(
                'Based on quotes you liked',
                style: theme.textTheme.bodySmall?.copyWith(
                  color: Colors.grey[600],
                ),
              ),
              const SizedBox(height: 16),
              _buildSuggestedQuotesContent(state, bloc),
            ],
          ),
        );
      },
    );
  }

  Widget _buildSuggestedQuotesContent(QuotesState state, QuotesBloc bloc) {
    if (state is QuotesLoading) {
      return const Center(
        child: Padding(
          padding: EdgeInsets.all(24.0),
          child: CircularProgressIndicator(),
        ),
      );
    }

    if (state is QuotesError) {
      return Center(
        child: Column(
          children: [
            Text(
              'Failed to load suggestions',
              style: TextStyle(color: Colors.grey[600]),
            ),
            const SizedBox(height: 8),
            TextButton(
              onPressed: () => bloc.add(const LoadSuggestedQuotes()),
              child: const Text('Try Again'),
            ),
          ],
        ),
      );
    }

    if (state is SuggestedQuotesLoaded) {
      if (state.quotes.isEmpty) {
        return Center(
          child: Padding(
            padding: const EdgeInsets.all(24.0),
            child: Text(
              'Like some quotes to get personalized suggestions!',
              style: TextStyle(color: Colors.grey[600]),
              textAlign: TextAlign.center,
            ),
          ),
        );
      }

      return SizedBox(
        height: 220,
        child: ListView.builder(
          scrollDirection: Axis.horizontal,
          padding: const EdgeInsets.only(right: 16),
          itemCount: state.quotes.length,
          itemBuilder: (context, index) {
            final quote = state.quotes[index];
            return _SuggestedQuoteCard(quote: quote);
          },
        ),
      );
    }

    return const SizedBox();
  }
}

class _CategoryCard extends StatelessWidget {
  final Map<String, dynamic> category;
  final VoidCallback onTap;

  const _CategoryCard({
    required this.category,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    final color = Color(category['color']);

    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(12),
      child: Container(
        decoration: BoxDecoration(
          gradient: LinearGradient(
            colors: [color.withOpacity(0.7), color],
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
          ),
          borderRadius: BorderRadius.circular(12),
          boxShadow: [
            BoxShadow(
              color: color.withOpacity(0.3),
              blurRadius: 8,
              offset: const Offset(0, 4),
            ),
          ],
        ),
        child: Center(
          child: Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Text(
                category['icon'],
                style: const TextStyle(fontSize: 24),
              ),
              const SizedBox(width: 8),
              Text(
                category['name'],
                style: const TextStyle(
                  color: Colors.white,
                  fontWeight: FontWeight.bold,
                  fontSize: 16,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _SuggestedQuoteCard extends StatefulWidget {
  final Quote quote;

  const _SuggestedQuoteCard({required this.quote});

  @override
  State<_SuggestedQuoteCard> createState() => _SuggestedQuoteCardState();
}

class _SuggestedQuoteCardState extends State<_SuggestedQuoteCard> {
  bool _isFavorited = false;
  bool _isLoading = true;

  @override
  void initState() {
    super.initState();
    _checkIfFavorited();
  }

  Future<void> _checkIfFavorited() async {
    // Check if already favorited - for now just set loading to false
    setState(() {
      _isLoading = false;
    });
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    return Container(
      width: 320,
      margin: const EdgeInsets.only(right: 16),
      child: Card(
        elevation: 3,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(16),
        ),
        child: Container(
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(16),
            gradient: LinearGradient(
              begin: Alignment.topLeft,
              end: Alignment.bottomRight,
              colors: [
                theme.colorScheme.surface,
                theme.colorScheme.surface.withOpacity(0.95),
              ],
            ),
          ),
          child: Padding(
            padding: const EdgeInsets.all(20),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                // Quote content
                Expanded(
                  child: SingleChildScrollView(
                    child: Text(
                      widget.quote.content,
                      style: theme.textTheme.bodyLarge?.copyWith(
                        fontSize: 15,
                        height: 1.5,
                        fontWeight: FontWeight.w500,
                      ),
                    ),
                  ),
                ),
                const SizedBox(height: 12),
                
                // Author with decorative line
                Row(
                  children: [
                    Container(
                      width: 3,
                      height: 20,
                      decoration: BoxDecoration(
                        color: theme.colorScheme.primary,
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
                          fontSize: 13,
                        ),
                        overflow: TextOverflow.ellipsis,
                      ),
                    ),
                  ],
                ),
                
                const SizedBox(height: 12),
                const Divider(height: 1),
                const SizedBox(height: 8),
                
                // Actions row
                Row(
                  mainAxisAlignment: MainAxisAlignment.end,
                  children: [
                    Text(
                      _isFavorited ? 'Saved' : 'Save',
                      style: TextStyle(
                        fontSize: 12,
                        color: Colors.grey[600],
                      ),
                    ),
                    const SizedBox(width: 4),
                    _isLoading
                        ? const SizedBox(
                            width: 20,
                            height: 20,
                            child: CircularProgressIndicator(strokeWidth: 2),
                          )
                        : IconButton(
                            icon: Icon(
                              _isFavorited ? Icons.favorite : Icons.favorite_border,
                              size: 24,
                              color: _isFavorited ? Colors.red : Colors.grey[600],
                            ),
                            onPressed: () async {
                              setState(() {
                                _isLoading = true;
                              });

                              context.read<QuotesBloc>().add(
                                    SaveFavoriteQuote(widget.quote),
                                  );

                              setState(() {
                                _isFavorited = true;
                                _isLoading = false;
                              });

                              ScaffoldMessenger.of(context).showSnackBar(
                                SnackBar(
                                  content: const Text('Added to favorites!'),
                                  duration: const Duration(seconds: 1),
                                  backgroundColor: Colors.green,
                                  behavior: SnackBarBehavior.floating,
                                  shape: RoundedRectangleBorder(
                                    borderRadius: BorderRadius.circular(10),
                                  ),
                                ),
                              );
                            },
                          ),
                  ],
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
