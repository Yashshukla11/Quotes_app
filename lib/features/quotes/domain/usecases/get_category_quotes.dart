import 'package:dartz/dartz.dart';
import '../../../../core/error/failures.dart';
import '../../../../core/usecase/usecase.dart';
import '../entities/quote.dart';
import '../repositories/quotes_repository.dart';

class GetCategoryQuotes implements UseCase<List<Quote>, String> {
  final QuotesRepository repository;

  GetCategoryQuotes(this.repository);

  @override
  Future<Either<Failure, List<Quote>>> call(String category) async {
    return await repository.getCategoryQuotes(category);
  }
}
