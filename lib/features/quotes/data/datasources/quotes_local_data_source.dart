import 'package:sqflite/sqflite.dart';
import 'package:path/path.dart';
import '../../../../core/constants/app_constants.dart';
import '../../../../core/error/failures.dart';
import '../models/quote_model.dart';

abstract class QuotesLocalDataSource {
  Future<List<QuoteModel>> getFavoriteQuotes();
  Future<void> saveFavoriteQuote(QuoteModel quote);
  Future<void> removeFavoriteQuote(String quoteId);
  Future<bool> isQuoteFavorite(String quoteId);
  Future<Database> get database;
}

class QuotesLocalDataSourceImpl implements QuotesLocalDataSource {
  static Database? _database;

  @override
  Future<Database> get database async {
    if (_database != null) return _database!;
    _database = await _initDatabase();
    return _database!;
  }

  Future<Database> _initDatabase() async {
    final dbPath = await getDatabasesPath();
    final path = join(dbPath, AppConstants.databaseName);

    return await openDatabase(
      path,
      version: AppConstants.databaseVersion,
      onCreate: (db, version) {
        return db.execute(
          '''
          CREATE TABLE ${AppConstants.quotesTableName} (
            id TEXT PRIMARY KEY,
            content TEXT NOT NULL,
            author TEXT NOT NULL
          )
          ''',
        );
      },
    );
  }

  @override
  Future<List<QuoteModel>> getFavoriteQuotes() async {
    try {
      final db = await database;
      final List<Map<String, dynamic>> maps = await db.query(
        AppConstants.quotesTableName,
        orderBy: 'id DESC',
      );

      return List.generate(maps.length, (i) {
        return QuoteModel(
          id: maps[i]['id'] as String,
          content: maps[i]['content'] as String,
          author: maps[i]['author'] as String,
        );
      });
    } catch (e) {
      throw CacheFailure('Failed to load favorites: $e');
    }
  }

  @override
  Future<void> saveFavoriteQuote(QuoteModel quote) async {
    try {
      final db = await database;
      await db.insert(
        AppConstants.quotesTableName,
        quote.toJson(),
        conflictAlgorithm: ConflictAlgorithm.replace,
      );
    } catch (e) {
      throw CacheFailure('Failed to save favorite: $e');
    }
  }

  @override
  Future<void> removeFavoriteQuote(String quoteId) async {
    try {
      final db = await database;
      await db.delete(
        AppConstants.quotesTableName,
        where: 'id = ?',
        whereArgs: [quoteId],
      );
    } catch (e) {
      throw CacheFailure('Failed to remove favorite: $e');
    }
  }

  @override
  Future<bool> isQuoteFavorite(String quoteId) async {
    try {
      final db = await database;
      final List<Map<String, dynamic>> maps = await db.query(
        AppConstants.quotesTableName,
        where: 'id = ?',
        whereArgs: [quoteId],
        limit: 1,
      );
      return maps.isNotEmpty;
    } catch (e) {
      throw CacheFailure('Failed to check favorite status: $e');
    }
  }
}
