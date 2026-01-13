import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'core/theme/app_theme.dart';
import 'core/di/injection_container.dart' as di;
import 'features/auth/presentation/bloc/auth_bloc.dart';
import 'features/auth/presentation/bloc/auth_event.dart';
import 'features/auth/presentation/bloc/auth_state.dart';
import 'features/auth/presentation/pages/login_page.dart';
import 'features/quotes/presentation/bloc/quotes_bloc.dart';
import 'features/quotes/presentation/pages/onboarding_page.dart';
import 'features/quotes/presentation/pages/home_page.dart';
import 'features/quotes/presentation/pages/favorites_page.dart';
import 'features/quotes/presentation/pages/settings_page.dart';
import 'features/quotes/presentation/widgets/bottom_nav.dart';

class App extends StatefulWidget {
  const App({super.key});

  @override
  State<App> createState() => _AppState();
}

class _AppState extends State<App> {
  int _currentIndex = 0;
  bool _isDarkMode = false;
  double _fontSize = 18.0;
  bool _isLoadingPreferences = true;
  late final AuthBloc _authBloc;
  final FirebaseFirestore _firestore = FirebaseFirestore.instance;
  final FirebaseAuth _firebaseAuth = FirebaseAuth.instance;

  @override
  void initState() {
    super.initState();
    _authBloc = di.sl<AuthBloc>();
    _authBloc.add(const CheckAuthStatus());
    _loadPreferences();
  }

  Future<void> _loadPreferences() async {
    try {
      final prefs = await SharedPreferences.getInstance();
      setState(() {
        _isDarkMode = prefs.getBool('isDarkMode') ?? false;
        _fontSize = prefs.getDouble('fontSize') ?? 18.0;
        _isLoadingPreferences = false;
      });
    } catch (e) {
      setState(() {
        _isLoadingPreferences = false;
      });
    }
  }

  Future<void> _saveDarkModePreference(bool value) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setBool('isDarkMode', value);
    setState(() {
      _isDarkMode = value;
    });
  }

  Future<void> _saveFontSizePreference(double value) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setDouble('fontSize', value);
    setState(() {
      _fontSize = value;
    });
  }

  @override
  void dispose() {
    _authBloc.close();
    super.dispose();
  }

  void _onTabTapped(int index) {
    setState(() {
      _currentIndex = index;
    });
  }

  Future<void> _completeOnboarding() async {
    final userId = _firebaseAuth.currentUser?.uid;
    if (userId != null) {
      await _firestore.collection('users').doc(userId).update({
        'hasSeenOnboarding': true,
        'isNewUser': false,
      });
      setState(() {}); // Trigger rebuild
    }
  }

  Future<bool> _shouldShowOnboarding() async {
    final userId = _firebaseAuth.currentUser?.uid;
    if (userId == null) return false;

    try {
      final userDoc = await _firestore.collection('users').doc(userId).get();
      if (!userDoc.exists) return false;

      final data = userDoc.data();
      final hasSeenOnboarding = data?['hasSeenOnboarding'] ?? true; // Default to true for existing users
      return !hasSeenOnboarding;
    } catch (e) {
      return false; // If error, don't show onboarding
    }
  }

  Widget _getCurrentPage() {
    switch (_currentIndex) {
      case 0:
        return const HomePage();
      case 1:
        return const FavoritesPage();
      case 2:
        return SettingsPage(
          isDarkMode: _isDarkMode,
          onThemeChanged: _saveDarkModePreference,
          fontSize: _fontSize,
          onFontSizeChanged: _saveFontSizePreference,
        );
      default:
        return const HomePage();
    }
  }

  @override
  Widget build(BuildContext context) {
    // Show loading while preferences are being loaded
    if (_isLoadingPreferences) {
      return MaterialApp(
        theme: AppTheme.lightTheme,
        darkTheme: AppTheme.darkTheme,
        home: const Scaffold(
          body: Center(child: CircularProgressIndicator()),
        ),
      );
    }

    return BlocProvider<AuthBloc>.value(
      value: _authBloc,
      child: MaterialApp(
        title: 'Daily Quote',
        theme: AppTheme.lightTheme,
        darkTheme: AppTheme.darkTheme,
        themeMode: _isDarkMode ? ThemeMode.dark : ThemeMode.light,
        home: BlocBuilder<AuthBloc, AuthState>(
          builder: (context, authState) {
            // Show loading while checking auth status
            if (authState is AuthLoading || authState is AuthInitial) {
              return const Scaffold(
                body: Center(child: CircularProgressIndicator()),
              );
            }

            // If unauthenticated, show login
            if (authState is Unauthenticated || authState is AuthError) {
              return BlocProvider<AuthBloc>.value(
                value: _authBloc,
                child: const LoginPage(),
              );
            }

            // If authenticated, check if should show onboarding
            return FutureBuilder<bool>(
              future: _shouldShowOnboarding(),
              builder: (context, snapshot) {
                // Show loading while checking onboarding status
                if (snapshot.connectionState == ConnectionState.waiting) {
                  return const Scaffold(
                    body: Center(child: CircularProgressIndicator()),
                  );
                }

                // Show onboarding if needed
                if (snapshot.data == true) {
                  return OnboardingPage(onGetStarted: _completeOnboarding);
                }

                // Otherwise show main app
                return BlocProvider(
                  create: (_) => di.sl<QuotesBloc>(),
                  child: Scaffold(
                    body: _getCurrentPage(),
                    bottomNavigationBar: BottomNav(
                      currentIndex: _currentIndex,
                      onTap: _onTabTapped,
                    ),
                  ),
                );
              },
            );
          },
        ),
      ),
    );
  }
}
