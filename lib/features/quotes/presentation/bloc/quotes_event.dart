import 'package:equatable/equatable.dart';
import '../../domain/entities/quote.dart';

abstract class QuotesEvent extends Equatable {
  const QuotesEvent();

  @override
  List<Object> get props => [];
}

class FetchRandomQuote extends QuotesEvent {
  const FetchRandomQuote();
}

class LoadFavorites extends QuotesEvent {
  const LoadFavorites();
}

class SaveFavoriteQuote extends QuotesEvent {
  final Quote quote;

  const SaveFavoriteQuote(this.quote);

  @override
  List<Object> get props => [quote];
}

class RemoveFavoriteQuote extends QuotesEvent {
  final String quoteId;

  const RemoveFavoriteQuote(this.quoteId);

  @override
  List<Object> get props => [quoteId];
}

class LoadCategoryQuotes extends QuotesEvent {
  final String category;

  const LoadCategoryQuotes(this.category);

  @override
  List<Object> get props => [category];
}

class LoadSuggestedQuotes extends QuotesEvent {
  const LoadSuggestedQuotes();
}

class TrackCategoryInteraction extends QuotesEvent {
  final String category;

  const TrackCategoryInteraction(this.category);

  @override
  List<Object> get props => [category];
}
