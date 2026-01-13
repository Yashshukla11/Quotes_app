import 'package:dartz/dartz.dart';
import '../../../../core/error/failures.dart';
import '../entities/quote.dart';

abstract class QuotesRepository {
  Future<Either<Failure, Quote>> getRandomQuote();
  Future<Either<Failure, List<Quote>>> getFavoriteQuotes();
  Future<Either<Failure, void>> saveFavoriteQuote(Quote quote);
  Future<Either<Failure, void>> removeFavoriteQuote(String quoteId);
  Future<Either<Failure, bool>> isQuoteFavorite(String quoteId);
  Future<Either<Failure, List<Quote>>> getCategoryQuotes(String category);
  Future<Either<Failure, List<Quote>>> getSuggestedQuotes();
  Future<Either<Failure, void>> trackQuoteInteraction(String category);
}
