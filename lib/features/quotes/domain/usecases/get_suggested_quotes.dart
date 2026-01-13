import 'package:dartz/dartz.dart';
import '../../../../core/error/failures.dart';
import '../../../../core/usecase/usecase.dart';
import '../entities/quote.dart';
import '../repositories/quotes_repository.dart';

class GetSuggestedQuotes implements UseCase<List<Quote>, NoParams> {
  final QuotesRepository repository;

  GetSuggestedQuotes(this.repository);

  @override
  Future<Either<Failure, List<Quote>>> call(NoParams params) async {
    return await repository.getSuggestedQuotes();
  }
}
