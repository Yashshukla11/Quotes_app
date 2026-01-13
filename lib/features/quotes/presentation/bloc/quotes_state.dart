import 'package:equatable/equatable.dart';
import '../../domain/entities/quote.dart';

abstract class QuotesState extends Equatable {
  const QuotesState();

  @override
  List<Object> get props => [];
}

class QuotesInitial extends QuotesState {
  const QuotesInitial();
}

class QuotesLoading extends QuotesState {
  const QuotesLoading();
}

class QuoteLoaded extends QuotesState {
  final Quote quote;
  final bool isFavorite;

  const QuoteLoaded(this.quote, {this.isFavorite = false});

  @override
  List<Object> get props => [quote, isFavorite];

  QuoteLoaded copyWith({Quote? quote, bool? isFavorite}) {
    return QuoteLoaded(
      quote ?? this.quote,
      isFavorite: isFavorite ?? this.isFavorite,
    );
  }
}

class FavoritesLoaded extends QuotesState {
  final List<Quote> favorites;

  const FavoritesLoaded(this.favorites);

  @override
  List<Object> get props => [favorites];
}

class QuotesError extends QuotesState {
  final String message;

  const QuotesError(this.message);

  @override
  List<Object> get props => [message];
}

class CategoryQuotesLoaded extends QuotesState {
  final String category;
  final List<Quote> quotes;

  const CategoryQuotesLoaded(this.category, this.quotes);

  @override
  List<Object> get props => [category, quotes];
}

class SuggestedQuotesLoaded extends QuotesState {
  final List<Quote> quotes;

  const SuggestedQuotesLoaded(this.quotes);

  @override
  List<Object> get props => [quotes];
}
