# 💬 Daily Quote App

A beautiful, feature-rich Flutter application that delivers daily inspirational quotes with AI-powered personalization, built following Clean Architecture principles with Firebase integration.

## 📥 Download APK

**🚀 Try the app now!**

[![Download APK](https://img.shields.io/badge/Download-APK-brightgreen?style=for-the-badge&logo=android)](https://drive.google.com/file/d/1jw5O7nuFBz03gU8zU13P9qrIKOzDbQJ_/view?usp=sharing)

**Direct Link:** [Download Daily Quote APK (59.4 MB)](https://drive.google.com/file/d/1jw5O7nuFBz03gU8zU13P9qrIKOzDbQJ_/view?usp=sharing)

### Installation
1. Download the APK from the link above
2. Open the downloaded file on your Android device
3. Enable "Install from Unknown Sources" if prompted
4. Tap "Install" and enjoy!

**Requirements:** Android 6.0 (API 23) or higher

---

## ✨ Features

### Core Features
- 📖 **Quote of the Day**: Get random inspirational quotes from ZenQuotes API
- ❤️ **Smart Favorites**: Save your favorite quotes with instant state management
- 🤖 **AI-Powered Suggestions**: Groq AI generates personalized quote recommendations
- 🎯 **Category Browsing**: Explore quotes by 8 different categories (Motivation, Inspiration, Success, etc.)
- 🔄 **Share**: Share quotes with friends via social media
- 📱 **Beautiful UI**: Modern, responsive design with smooth animations

### Authentication
- 📧 **Email/Password Login**: Secure authentication with Firebase
- 🔐 **Email/Password Signup**: Easy account creation
- 🔑 **Google Sign-In**: One-tap authentication with Google
- 👤 **User Profiles**: Personalized user experience
- 🚪 **Onboarding**: Beautiful onboarding screen for new users only

### Smart Features
- 💡 **Personalized Suggestions**: AI analyzes your liked quotes and suggests similar ones
- 📊 **Preference Tracking**: System learns from your interactions
- 🔄 **Smart Caching**: Firestore-based caching for instant loading
- ♻️ **Auto-Refresh**: Suggestions update when your preferences change
- 🌓 **Dark Mode**: Toggle between light and dark themes
- 🎨 **Custom Font Sizes**: Adjustable text size for better readability

## 🏗️ Architecture

This app follows **Clean Architecture** with three distinct layers:

### Presentation Layer
- UI components built with Flutter widgets
- BLoC pattern for state management
- Reactive UI updates with StreamBuilder and BlocBuilder

### Domain Layer
- Business logic and use cases
- Entity definitions
- Repository interfaces (contracts)

### Data Layer
- Firebase Authentication integration
- Firestore for user data and favorites
- Groq AI integration for quote generation
- ZenQuotes API for daily quotes
- Repository implementations

## 🛠️ Tech Stack

### Core
- **Flutter** - Cross-platform UI framework
- **Dart** - Programming language

### State Management
- **flutter_bloc** (^8.1.6) - Business Logic Component pattern
- **bloc** (^8.1.4) - Core BLoC library
- **equatable** (^2.0.5) - Value equality

### Backend & Database
- **Firebase Core** (^3.15.2) - Firebase SDK
- **Firebase Auth** (^5.7.0) - Authentication
- **Cloud Firestore** (^5.6.12) - NoSQL database
- **Google Sign-In** (^6.3.0) - Google authentication

### Networking & AI
- **Dio** (^5.4.0) - HTTP client for API calls
- **http** (^1.2.2) - HTTP client for Groq AI
- **Groq AI** - AI-powered quote generation (llama-3.1-8b-instant)

### Local Storage
- **sqflite** (^2.3.0) - Local SQLite database (legacy support)
- **path_provider** (^2.1.1) - File system paths

### UI & Utilities
- **share_plus** (^7.2.2) - Share functionality
- **flutter_svg** (^2.0.9) - SVG rendering
- **get_it** (^7.7.0) - Dependency injection
- **dartz** (^0.10.1) - Functional programming utilities

## 🚀 Getting Started

### Prerequisites

- Flutter SDK (>=3.5.4 <4.0.0)
- Dart SDK (>=3.5.4 <4.0.0)
- Android Studio / Xcode (for mobile development)
- Firebase project setup
- Groq AI API key

### Firebase Setup

1. Create a Firebase project at [Firebase Console](https://console.firebase.google.com/)
2. Add Android/iOS apps to your Firebase project
3. Download configuration files:
   - Android: `google-services.json` → `android/app/`
   - iOS: `GoogleService-Info.plist` → `ios/Runner/`
4. Enable Authentication methods:
   - Email/Password
   - Google Sign-In
5. Create a Firestore database in production mode


### Installation

1. Clone the repository:
```bash
git clone <repository-url>
cd Quotes_app
```

2. Install dependencies:
```bash
flutter pub get
```

3. Configure Firebase:
```bash
# Update firebase_options.dart with your Firebase config
```

4. Run the app:
```bash
flutter run
```

## 📁 Project Structure

```
lib/
├── main.dart                          # App entry point
├── app.dart                           # Root app widget with auth logic
├── firebase_options.dart              # Firebase configuration
├── core/
│   ├── constants/
│   │   └── app_constants.dart         # App-wide constants, API keys
│   ├── di/
│   │   └── injection_container.dart   # Dependency injection setup
│   ├── error/
│   │   └── failures.dart              # Error handling classes
│   ├── theme/
│   │   └── app_theme.dart             # Light & dark themes
│   └── usecase/
│       └── usecase.dart               # Base use case class
└── features/
    ├── auth/                          # Authentication feature
    │   ├── data/
    │   │   ├── datasources/
    │   │   │   └── auth_remote_data_source.dart
    │   │   ├── models/
    │   │   │   └── user_model.dart
    │   │   └── repositories/
    │   │       └── auth_repository_impl.dart
    │   ├── domain/
    │   │   ├── entities/
    │   │   │   └── user_entity.dart
    │   │   ├── repositories/
    │   │   │   └── auth_repository.dart
    │   │   └── usecases/
    │   │       ├── sign_in.dart
    │   │       ├── sign_up.dart
    │   │       ├── sign_out.dart
    │   │       ├── get_current_user.dart
    │   │       └── sign_in_with_google.dart
    │   └── presentation/
    │       ├── bloc/
    │       │   ├── auth_bloc.dart
    │       │   ├── auth_event.dart
    │       │   └── auth_state.dart
    │       └── pages/
    │           ├── login_page.dart
    │           └── signup_page.dart
    └── quotes/                        # Quotes feature
        ├── data/
        │   ├── datasources/
        │   │   ├── quotes_remote_data_source.dart    # ZenQuotes API
        │   │   ├── quotes_firestore_data_source.dart # Firestore
        │   │   └── groq_ai_data_source.dart          # Groq AI
        │   ├── models/
        │   │   └── quote_model.dart
        │   └── repositories/
        │       └── quotes_repository_impl.dart
        ├── domain/
        │   ├── entities/
        │   │   ├── quote.dart
        │   │   └── quote_category.dart
        │   ├── repositories/
        │   │   └── quotes_repository.dart
        │   └── usecases/
        │       ├── get_random_quote.dart
        │       ├── get_favorite_quotes.dart
        │       ├── save_favorite_quote.dart
        │       ├── remove_favorite_quote.dart
        │       ├── is_quote_favorite.dart
        │       ├── get_category_quotes.dart
        │       ├── get_suggested_quotes.dart
        │       └── track_quote_interaction.dart
        └── presentation/
            ├── bloc/
            │   ├── quotes_bloc.dart
            │   ├── quotes_event.dart
            │   └── quotes_state.dart
            ├── pages/
            │   ├── home_page.dart
            │   ├── favorites_page.dart
            │   ├── settings_page.dart
            │   ├── onboarding_page.dart
            │   ├── quote_detail_page.dart
            │   └── category_quotes_page.dart
            └── widgets/
                ├── bottom_nav.dart
                ├── quote_card.dart
                └── primary_button.dart
```

## 🎯 How It Works

### Authentication Flow
1. User opens app → Shows login/signup if not authenticated
2. New users see onboarding screen (only once)
3. Existing users go directly to home page
4. Google Sign-In: One-tap authentication with Google account

### Home Page Layout
1. **Quote of the Day** (Top)
   - Random quote from ZenQuotes API
   - Heart icon to favorite (turns red when liked)
   - "New Quote" button for refresh

2. **Browse by Category** (Middle)
   - 8 colorful category cards with emojis
   - Click to see AI-generated quotes for that category
   - System tracks interaction for personalization

3. **Suggested For You** (Bottom)
   - AI-powered personalized recommendations
   - Based on categories you've liked
   - Horizontal scrollable carousel
   - Smart caching for instant loading

### AI Personalization
1. User likes quotes from "Motivation" category
2. System tracks preference in Firestore
3. Groq AI generates 5 personalized suggestions
4. Suggestions cached with category hash
5. When preferences change, cache invalidated
6. New suggestions generated automatically

### Smart Caching System
```
Firestore Structure:
/users/{userId}/
  ├── preferences/categories/
  │   ├── liked: ["motivation", "success"]
  │   ├── categoriesHash: "motivation,success"
  │   └── lastUpdated: timestamp
  └── suggested_quotes/current/
      ├── quotes: [array of quote objects]
      ├── generatedAt: timestamp
      └── categoriesHash: "motivation,success"
```

## 📝 Quote Categories

1. 💪 **Motivation** - Inspiring quotes to keep you going
2. ✨ **Inspiration** - Spark creativity and new ideas
3. 🎯 **Success** - Wisdom for achieving goals
4. 😊 **Happiness** - Quotes about joy and contentment
5. 🦉 **Wisdom** - Life lessons and deep insights
6. 🌟 **Life** - Reflections on living well
7. ❤️ **Love** - Quotes about relationships and compassion
8. 🦁 **Courage** - Quotes about bravery and strength

## 🔥 Firebase Collections

### Users Collection
```javascript
/users/{userId}
  - id: string
  - email: string
  - displayName: string
  - isNewUser: boolean
  - hasSeenOnboarding: boolean
  - createdAt: timestamp
  - lastLogin: timestamp
```

### Favorites Collection
```javascript
/users/{userId}/favorites/{quoteId}
  - id: string
  - content: string
  - author: string
  - savedAt: timestamp
```

### Preferences Collection
```javascript
/users/{userId}/preferences/categories
  - liked: string[]
  - categoriesHash: string
  - lastUpdated: timestamp
```

## 🎨 UI Features

- **Material Design 3** components
- **Gradient backgrounds** on category cards
- **Smooth animations** and transitions
- **Pull-to-refresh** on all list views
- **Loading states** with progress indicators
- **Error handling** with retry options
- **Snackbar notifications** for user feedback
- **Bottom navigation** for easy navigation
- **Responsive layout** for all screen sizes

## 🔧 Configuration

### Update API Keys
Edit `lib/core/constants/app_constants.dart`:
```dart
class AppConstants {
  static const String groqApiKey = 'your-groq-api-key';
  static const String groqModel = 'llama-3.1-8b-instant';
  // ... other constants
}
```

## 🧪 Testing

```bash
# Run all tests
flutter test

# Run with coverage
flutter test --coverage

# Analyze code
flutter analyze
```

## 📱 Building

### Android
```bash
flutter build apk --release
# or
flutter build appbundle --release
```

### iOS
```bash
flutter build ios --release
```


## 📄 APIs Used

- **ZenQuotes API**: https://zenquotes.io/ - Free random quotes
- **Groq AI API**: https://groq.com/ - AI-powered quote generation
- **Firebase**: https://firebase.google.com/ - Backend services

## 🤝 Contributing

Contributions are welcome! Please feel free to submit a Pull Request.

## 📜 License

This project is open source and available under the MIT License.

## 👨‍💻 Author

Built with ❤️ using Flutter and Firebase

## 🙏 Acknowledgments

- ZenQuotes for providing free quote API
- Groq for AI-powered quote generation
- Firebase for backend infrastructure
