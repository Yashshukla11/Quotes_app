import 'package:dartz/dartz.dart';
import '../../../../core/error/failures.dart';
import '../../../../core/usecase/usecase.dart';
import '../entities/quote.dart';
import '../repositories/quotes_repository.dart';

class GetRandomQuote implements UseCase<Quote, NoParams> {
  final QuotesRepository repository;

  GetRandomQuote(this.repository);

  @override
  Future<Either<Failure, Quote>> call(NoParams params) async {
    return await repository.getRandomQuote();
  }
}
