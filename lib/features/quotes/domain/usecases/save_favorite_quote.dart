import 'package:dartz/dartz.dart';
import '../../../../core/error/failures.dart';
import '../../../../core/usecase/usecase.dart';
import '../entities/quote.dart';
import '../repositories/quotes_repository.dart';

class SaveFavoriteQuote implements UseCase<void, Quote> {
  final QuotesRepository repository;

  SaveFavoriteQuote(this.repository);

  @override
  Future<Either<Failure, void>> call(Quote params) async {
    return await repository.saveFavoriteQuote(params);
  }
}
