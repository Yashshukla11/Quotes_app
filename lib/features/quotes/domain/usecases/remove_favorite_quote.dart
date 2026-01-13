import 'package:dartz/dartz.dart';
import '../../../../core/error/failures.dart';
import '../../../../core/usecase/usecase.dart';
import '../repositories/quotes_repository.dart';

class RemoveFavoriteQuote implements UseCase<void, String> {
  final QuotesRepository repository;

  RemoveFavoriteQuote(this.repository);

  @override
  Future<Either<Failure, void>> call(String params) async {
    return await repository.removeFavoriteQuote(params);
  }
}
