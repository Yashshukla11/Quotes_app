import 'package:dio/dio.dart';
import '../../../../core/constants/app_constants.dart';
import '../../../../core/error/failures.dart';
import '../models/quote_model.dart';

abstract class QuotesRemoteDataSource {
  Future<QuoteModel> getRandomQuote();
}

class QuotesRemoteDataSourceImpl implements QuotesRemoteDataSource {
  final Dio dio;

  QuotesRemoteDataSourceImpl({required this.dio});

  @override
  Future<QuoteModel> getRandomQuote() async {
    try {
      final response = await dio.get('${AppConstants.zenQuotesBaseUrl}/random');
      
      if (response.statusCode == 200 && response.data is List && response.data.isNotEmpty) {
        final quoteData = response.data[0] as Map<String, dynamic>;
        final quote = QuoteModel.fromJson(quoteData);
        // Generate unique ID if not present
        return QuoteModel(
          id: quote.id.isEmpty 
              ? DateTime.now().millisecondsSinceEpoch.toString() 
              : quote.id,
          content: quote.content,
          author: quote.author,
        );
      } else {
        throw const NetworkFailure('Failed to fetch quote');
      }
    } on DioException catch (e) {
      throw NetworkFailure('Network error: ${e.message}');
    } catch (e) {
      throw NetworkFailure('Unexpected error: $e');
    }
  }
}
