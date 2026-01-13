import 'package:dio/dio.dart';
import 'package:get_it/get_it.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:google_sign_in/google_sign_in.dart';
import 'package:http/http.dart' as http;
import '../../features/quotes/data/datasources/quotes_remote_data_source.dart';
import '../../features/quotes/data/datasources/quotes_firestore_data_source.dart';
import '../../features/quotes/data/datasources/groq_ai_data_source.dart';
import '../../features/quotes/data/repositories/quotes_repository_impl.dart';
import '../../features/quotes/domain/repositories/quotes_repository.dart';
import '../../features/quotes/domain/usecases/get_random_quote.dart';
import '../../features/quotes/domain/usecases/get_favorite_quotes.dart';
import '../../features/quotes/domain/usecases/save_favorite_quote.dart';
import '../../features/quotes/domain/usecases/remove_favorite_quote.dart';
import '../../features/quotes/domain/usecases/is_quote_favorite.dart';
import '../../features/quotes/domain/usecases/get_category_quotes.dart';
import '../../features/quotes/domain/usecases/get_suggested_quotes.dart';
import '../../features/quotes/domain/usecases/track_quote_interaction.dart';
import '../../features/quotes/presentation/bloc/quotes_bloc.dart';
import '../../features/auth/data/datasources/auth_remote_data_source.dart';
import '../../features/auth/data/repositories/auth_repository_impl.dart';
import '../../features/auth/domain/repositories/auth_repository.dart';
import '../../features/auth/domain/usecases/sign_in.dart';
import '../../features/auth/domain/usecases/sign_up.dart';
import '../../features/auth/domain/usecases/sign_out.dart';
import '../../features/auth/domain/usecases/get_current_user.dart';
import '../../features/auth/domain/usecases/sign_in_with_google.dart';
import '../../features/auth/presentation/bloc/auth_bloc.dart';
import '../constants/app_constants.dart';

final sl = GetIt.instance;

Future<void> init() async {
  // BLoCs
  sl.registerFactory(
    () => AuthBloc(
      signIn: sl(),
      signUp: sl(),
      signOut: sl(),
      getCurrentUser: sl(),
      signInWithGoogle: sl(),
      authRepository: sl(),
    ),
  );

  sl.registerFactory(
    () => QuotesBloc(
      getRandomQuote: sl(),
      getFavoriteQuotes: sl(),
      saveFavoriteQuote: sl(),
      removeFavoriteQuote: sl(),
      isQuoteFavorite: sl(),
      getCategoryQuotes: sl(),
      getSuggestedQuotes: sl(),
      trackQuoteInteraction: sl(),
    ),
  );

  // Auth Use cases
  sl.registerLazySingleton(() => SignIn(sl()));
  sl.registerLazySingleton(() => SignUp(sl()));
  sl.registerLazySingleton(() => SignOut(sl()));
  sl.registerLazySingleton(() => GetCurrentUser(sl()));
  sl.registerLazySingleton(() => SignInWithGoogle(sl()));

  // Quotes Use cases
  sl.registerLazySingleton(() => GetRandomQuote(sl()));
  sl.registerLazySingleton(() => GetFavoriteQuotes(sl()));
  sl.registerLazySingleton(() => SaveFavoriteQuote(sl()));
  sl.registerLazySingleton(() => RemoveFavoriteQuote(sl()));
  sl.registerLazySingleton(() => IsQuoteFavorite(sl()));
  sl.registerLazySingleton(() => GetCategoryQuotes(sl()));
  sl.registerLazySingleton(() => GetSuggestedQuotes(sl()));
  sl.registerLazySingleton(() => TrackQuoteInteraction(sl()));

  // Repositories
  sl.registerLazySingleton<AuthRepository>(
    () => AuthRepositoryImpl(remoteDataSource: sl()),
  );

  sl.registerLazySingleton<QuotesRepository>(
    () => QuotesRepositoryImpl(
      remoteDataSource: sl(),
      firestoreDataSource: sl(),
      groqDataSource: sl(),
      firebaseAuth: sl(),
      firestore: sl(),
    ),
  );

  // Data sources
  sl.registerLazySingleton<AuthRemoteDataSource>(
    () => AuthRemoteDataSourceImpl(
      firebaseAuth: sl(),
      firestore: sl(),
      googleSignIn: sl(),
    ),
  );

  sl.registerLazySingleton<QuotesRemoteDataSource>(
    () => QuotesRemoteDataSourceImpl(dio: sl()),
  );

  sl.registerLazySingleton<QuotesFirestoreDataSource>(
    () => QuotesFirestoreDataSourceImpl(
      firestore: sl(),
      firebaseAuth: sl(),
    ),
  );

  sl.registerLazySingleton<GroqAIDataSource>(
    () => GroqAIDataSourceImpl(client: http.Client()),
  );

  // External
  sl.registerLazySingleton(() => FirebaseAuth.instance);
  sl.registerLazySingleton(() => FirebaseFirestore.instance);
  sl.registerLazySingleton(() => GoogleSignIn());

  sl.registerLazySingleton(() => Dio(BaseOptions(
    baseUrl: AppConstants.zenQuotesBaseUrl,
    connectTimeout: const Duration(seconds: 10),
    receiveTimeout: const Duration(seconds: 10),
  )));
}
