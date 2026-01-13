import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import '../../../../core/error/failures.dart';
import '../models/quote_model.dart';

abstract class QuotesFirestoreDataSource {
  Future<List<QuoteModel>> getFavoriteQuotes();
  Future<void> saveFavoriteQuote(QuoteModel quote);
  Future<void> removeFavoriteQuote(String quoteId);
  Future<bool> isQuoteFavorite(String quoteId);
}

class QuotesFirestoreDataSourceImpl implements QuotesFirestoreDataSource {
  final FirebaseFirestore firestore;
  final FirebaseAuth firebaseAuth;

  QuotesFirestoreDataSourceImpl({
    required this.firestore,
    required this.firebaseAuth,
  });

  String? get _userId => firebaseAuth.currentUser?.uid;

  @override
  Future<List<QuoteModel>> getFavoriteQuotes() async {
    try {
      if (_userId == null) {
        throw const CacheFailure('User not authenticated');
      }

      final snapshot = await firestore
          .collection('users')
          .doc(_userId)
          .collection('favorites')
          .orderBy('savedAt', descending: true)
          .get();

      return snapshot.docs.map((doc) {
        final data = doc.data();
        return QuoteModel(
          id: data['id'] as String,
          content: data['content'] as String,
          author: data['author'] as String,
        );
      }).toList();
    } catch (e) {
      throw CacheFailure('Failed to load favorites: $e');
    }
  }

  @override
  Future<void> saveFavoriteQuote(QuoteModel quote) async {
    try {
      if (_userId == null) {
        throw const CacheFailure('User not authenticated');
      }

      await firestore
          .collection('users')
          .doc(_userId)
          .collection('favorites')
          .doc(quote.id)
          .set({
        'id': quote.id,
        'content': quote.content,
        'author': quote.author,
        'savedAt': FieldValue.serverTimestamp(),
      });
    } catch (e) {
      throw CacheFailure('Failed to save favorite: $e');
    }
  }

  @override
  Future<void> removeFavoriteQuote(String quoteId) async {
    try {
      if (_userId == null) {
        throw const CacheFailure('User not authenticated');
      }

      await firestore
          .collection('users')
          .doc(_userId)
          .collection('favorites')
          .doc(quoteId)
          .delete();
    } catch (e) {
      throw CacheFailure('Failed to remove favorite: $e');
    }
  }

  @override
  Future<bool> isQuoteFavorite(String quoteId) async {
    try {
      if (_userId == null) {
        return false;
      }

      final doc = await firestore
          .collection('users')
          .doc(_userId)
          .collection('favorites')
          .doc(quoteId)
          .get();

      return doc.exists;
    } catch (e) {
      throw CacheFailure('Failed to check favorite status: $e');
    }
  }
}
