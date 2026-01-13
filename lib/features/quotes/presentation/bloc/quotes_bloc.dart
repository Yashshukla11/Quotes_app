import 'package:flutter_bloc/flutter_bloc.dart';
import '../../../../core/usecase/usecase.dart';
import '../../domain/usecases/get_random_quote.dart';
import '../../domain/usecases/get_favorite_quotes.dart';
import '../../domain/usecases/save_favorite_quote.dart' as save_use_case;
import '../../domain/usecases/remove_favorite_quote.dart' as remove_use_case;
import '../../domain/usecases/is_quote_favorite.dart';
import '../../domain/usecases/get_category_quotes.dart';
import '../../domain/usecases/get_suggested_quotes.dart';
import '../../domain/usecases/track_quote_interaction.dart';
import 'quotes_event.dart';
import 'quotes_state.dart';

class QuotesBloc extends Bloc<QuotesEvent, QuotesState> {
  final GetRandomQuote getRandomQuote;
  final GetFavoriteQuotes getFavoriteQuotes;
  final save_use_case.SaveFavoriteQuote saveFavoriteQuote;
  final remove_use_case.RemoveFavoriteQuote removeFavoriteQuote;
  final IsQuoteFavorite isQuoteFavorite;
  final GetCategoryQuotes getCategoryQuotes;
  final GetSuggestedQuotes getSuggestedQuotes;
  final TrackQuoteInteraction trackQuoteInteraction;

  QuotesBloc({
    required this.getRandomQuote,
    required this.getFavoriteQuotes,
    required this.saveFavoriteQuote,
    required this.removeFavoriteQuote,
    required this.isQuoteFavorite,
    required this.getCategoryQuotes,
    required this.getSuggestedQuotes,
    required this.trackQuoteInteraction,
  }) : super(const QuotesInitial()) {
    on<FetchRandomQuote>(_onFetchRandomQuote);
    on<LoadFavorites>(_onLoadFavorites);
    on<SaveFavoriteQuote>(_onSaveFavoriteQuote);
    on<RemoveFavoriteQuote>(_onRemoveFavoriteQuote);
    on<LoadCategoryQuotes>(_onLoadCategoryQuotes);
    on<LoadSuggestedQuotes>(_onLoadSuggestedQuotes);
    on<TrackCategoryInteraction>(_onTrackCategoryInteraction);
  }

  Future<void> _onFetchRandomQuote(
    FetchRandomQuote event,
    Emitter<QuotesState> emit,
  ) async {
    emit(const QuotesLoading());
    final result = await getRandomQuote(const NoParams());
    await result.fold(
      (failure) async => emit(QuotesError(failure.message)),
      (quote) async {
        // Check if this quote is already favorited
        final favoriteResult = await isQuoteFavorite(quote.id);
        favoriteResult.fold(
          (failure) => emit(QuoteLoaded(quote, isFavorite: false)),
          (isFav) => emit(QuoteLoaded(quote, isFavorite: isFav)),
        );
      },
    );
  }

  Future<void> _onLoadFavorites(
    LoadFavorites event,
    Emitter<QuotesState> emit,
  ) async {
    emit(const QuotesLoading());
    final result = await getFavoriteQuotes(const NoParams());
    result.fold(
      (failure) => emit(QuotesError(failure.message)),
      (favorites) => emit(FavoritesLoaded(favorites)),
    );
  }

  Future<void> _onSaveFavoriteQuote(
    SaveFavoriteQuote event,
    Emitter<QuotesState> emit,
  ) async {
    final result = await saveFavoriteQuote(event.quote);
    result.fold(
      (failure) => emit(QuotesError(failure.message)),
      (_) {
        // Update the state based on current context
        if (state is FavoritesLoaded) {
          // Reload favorites if we're on the favorites page
          add(const LoadFavorites());
        } else if (state is QuoteLoaded) {
          // Update the current quote to show it's now favorited
          final currentState = state as QuoteLoaded;
          emit(currentState.copyWith(isFavorite: true));
        }
      },
    );
  }

  Future<void> _onRemoveFavoriteQuote(
    RemoveFavoriteQuote event,
    Emitter<QuotesState> emit,
  ) async {
    final result = await removeFavoriteQuote(event.quoteId);
    result.fold(
      (failure) => emit(QuotesError(failure.message)),
      (_) {
        // Reload favorites after removing
        add(const LoadFavorites());
      },
    );
  }

  Future<void> _onLoadCategoryQuotes(
    LoadCategoryQuotes event,
    Emitter<QuotesState> emit,
  ) async {
    emit(const QuotesLoading());
    final result = await getCategoryQuotes(event.category);
    result.fold(
      (failure) => emit(QuotesError(failure.message)),
      (quotes) => emit(CategoryQuotesLoaded(event.category, quotes)),
    );
  }

  Future<void> _onLoadSuggestedQuotes(
    LoadSuggestedQuotes event,
    Emitter<QuotesState> emit,
  ) async {
    emit(const QuotesLoading());
    final result = await getSuggestedQuotes(const NoParams());
    result.fold(
      (failure) => emit(QuotesError(failure.message)),
      (quotes) => emit(SuggestedQuotesLoaded(quotes)),
    );
  }

  Future<void> _onTrackCategoryInteraction(
    TrackCategoryInteraction event,
    Emitter<QuotesState> emit,
  ) async {
    await trackQuoteInteraction(event.category);
    // Silent operation - no state change needed
  }
}
