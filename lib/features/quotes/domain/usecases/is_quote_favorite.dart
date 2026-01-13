import 'package:dartz/dartz.dart';
import '../../../../core/error/failures.dart';
import '../../../../core/usecase/usecase.dart';
import '../repositories/quotes_repository.dart';

class IsQuoteFavorite implements UseCase<bool, String> {
  final QuotesRepository repository;

  IsQuoteFavorite(this.repository);

  @override
  Future<Either<Failure, bool>> call(String quoteId) async {
    return await repository.isQuoteFavorite(quoteId);
  }
}
