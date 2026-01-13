import 'package:dartz/dartz.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import '../../../../core/error/failures.dart';
import '../../domain/entities/quote.dart';
import '../../domain/repositories/quotes_repository.dart';
import '../datasources/quotes_remote_data_source.dart';
import '../datasources/quotes_firestore_data_source.dart';
import '../datasources/groq_ai_data_source.dart';
import '../models/quote_model.dart';

class QuotesRepositoryImpl implements QuotesRepository {
  final QuotesRemoteDataSource remoteDataSource;
  final QuotesFirestoreDataSource firestoreDataSource;
  final GroqAIDataSource groqDataSource;
  final FirebaseAuth firebaseAuth;
  final FirebaseFirestore firestore;

  QuotesRepositoryImpl({
    required this.remoteDataSource,
    required this.firestoreDataSource,
    required this.groqDataSource,
    required this.firebaseAuth,
    required this.firestore,
  });

  @override
  Future<Either<Failure, Quote>> getRandomQuote() async {
    try {
      final quoteModel = await remoteDataSource.getRandomQuote();
      return Right(quoteModel);
    } on NetworkFailure catch (failure) {
      return Left(failure);
    } catch (e) {
      return Left(UnknownFailure('Unexpected error: $e'));
    }
  }

  @override
  Future<Either<Failure, List<Quote>>> getFavoriteQuotes() async {
    try {
      final quoteModels = await firestoreDataSource.getFavoriteQuotes();
      return Right(quoteModels);
    } on CacheFailure catch (failure) {
      return Left(failure);
    } catch (e) {
      return Left(UnknownFailure('Unexpected error: $e'));
    }
  }

  @override
  Future<Either<Failure, void>> saveFavoriteQuote(Quote quote) async {
    try {
      final quoteModel = QuoteModel(
        id: quote.id,
        content: quote.content,
        author: quote.author,
      );
      await firestoreDataSource.saveFavoriteQuote(quoteModel);
      
      // Invalidate suggested quotes cache when favorites change
      final userId = firebaseAuth.currentUser?.uid;
      if (userId != null) {
        await _invalidateSuggestedQuotesCache(userId);
      }
      
      return const Right(null);
    } on CacheFailure catch (failure) {
      return Left(failure);
    } catch (e) {
      return Left(UnknownFailure('Unexpected error: $e'));
    }
  }

  Future<void> _invalidateSuggestedQuotesCache(String userId) async {
    try {
      // Delete the cached suggested quotes to force regeneration
      await firestore
          .collection('users')
          .doc(userId)
          .collection('suggested_quotes')
          .doc('current')
          .delete();
    } catch (e) {
      // Silently fail - not critical
    }
  }

  @override
  Future<Either<Failure, void>> removeFavoriteQuote(String quoteId) async {
    try {
      await firestoreDataSource.removeFavoriteQuote(quoteId);
      return const Right(null);
    } on CacheFailure catch (failure) {
      return Left(failure);
    } catch (e) {
      return Left(UnknownFailure('Unexpected error: $e'));
    }
  }

  @override
  Future<Either<Failure, bool>> isQuoteFavorite(String quoteId) async {
    try {
      final isFavorite = await firestoreDataSource.isQuoteFavorite(quoteId);
      return Right(isFavorite);
    } on CacheFailure catch (failure) {
      return Left(failure);
    } catch (e) {
      return Left(UnknownFailure('Unexpected error: $e'));
    }
  }

  @override
  Future<Either<Failure, List<Quote>>> getCategoryQuotes(String category) async {
    try {
      final quotes = await groqDataSource.generateQuotesForCategory(category, count: 15);
      return Right(quotes);
    } on NetworkFailure catch (failure) {
      return Left(failure);
    } catch (e) {
      return Left(UnknownFailure('Failed to get category quotes: $e'));
    }
  }

  @override
  Future<Either<Failure, List<Quote>>> getSuggestedQuotes() async {
    try {
      final userId = firebaseAuth.currentUser?.uid;
      if (userId == null) {
        // Return default suggestions for non-authenticated users
        return await getCategoryQuotes('motivation');
      }

      // Get user's liked categories from Firestore
      final prefsDoc = await firestore
          .collection('users')
          .doc(userId)
          .collection('preferences')
          .doc('categories')
          .get();

      List<String> likedCategories = [];
      String? lastCategoriesHash;

      if (prefsDoc.exists && prefsDoc.data() != null) {
        likedCategories = (prefsDoc.data()!['liked'] as List?)?.cast<String>() ?? [];
        lastCategoriesHash = prefsDoc.data()!['categoriesHash'] as String?;
      }

      if (likedCategories.isEmpty) {
        // Default categories for new users
        likedCategories = ['motivation', 'inspiration', 'success'];
      }

      // Create a hash of current categories to detect changes
      final currentHash = likedCategories.join(',');

      // Check if we have cached suggested quotes
      final cachedQuotesDoc = await firestore
          .collection('users')
          .doc(userId)
          .collection('suggested_quotes')
          .doc('current')
          .get();

      // If categories haven't changed and we have cached quotes, return them
      if (cachedQuotesDoc.exists && 
          lastCategoriesHash == currentHash &&
          cachedQuotesDoc.data() != null) {
        final quotesData = cachedQuotesDoc.data()!['quotes'] as List?;
        if (quotesData != null && quotesData.isNotEmpty) {
          final cachedQuotes = quotesData
              .map((q) => QuoteModel.fromJson(q as Map<String, dynamic>))
              .toList();
          return Right(cachedQuotes);
        }
      }

      // Generate new quotes if categories changed or no cache exists
      final quotes = await groqDataSource.generateSuggestedQuotes(
        likedCategories,
        count: 5,
      );

      // Cache the new suggested quotes in Firestore
      await firestore
          .collection('users')
          .doc(userId)
          .collection('suggested_quotes')
          .doc('current')
          .set({
        'quotes': quotes.map((q) => {
          'id': q.id,
          'content': q.content,
          'author': q.author,
        }).toList(),
        'generatedAt': FieldValue.serverTimestamp(),
        'categoriesHash': currentHash,
      });

      // Update the categories hash in preferences
      await firestore
          .collection('users')
          .doc(userId)
          .collection('preferences')
          .doc('categories')
          .set({
        'categoriesHash': currentHash,
      }, SetOptions(merge: true));

      return Right(quotes);
    } on NetworkFailure catch (failure) {
      return Left(failure);
    } catch (e) {
      return Left(UnknownFailure('Failed to get suggested quotes: $e'));
    }
  }

  @override
  Future<Either<Failure, void>> trackQuoteInteraction(String category) async {
    try {
      final userId = firebaseAuth.currentUser?.uid;
      if (userId == null) return const Right(null);

      await firestore
          .collection('users')
          .doc(userId)
          .collection('preferences')
          .doc('categories')
          .set({
        'liked': FieldValue.arrayUnion([category]),
        'lastUpdated': FieldValue.serverTimestamp(),
      }, SetOptions(merge: true));

      return const Right(null);
    } on CacheFailure catch (failure) {
      return Left(failure);
    } catch (e) {
      return Left(CacheFailure('Failed to track interaction: $e'));
    }
  }
}
