import 'package:dartz/dartz.dart';
import '../../../../core/error/failures.dart';
import '../../../../core/usecase/usecase.dart';
import '../repositories/quotes_repository.dart';

class TrackQuoteInteraction implements UseCase<void, String> {
  final QuotesRepository repository;

  TrackQuoteInteraction(this.repository);

  @override
  Future<Either<Failure, void>> call(String category) async {
    return await repository.trackQuoteInteraction(category);
  }
}
