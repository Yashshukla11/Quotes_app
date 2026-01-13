# Daily Quote App – Clean Architecture Implementation Guide

## Purpose

This document defines the complete implementation plan for the Daily Quote mobile application using Flutter and Clean Architecture.  
It is intended to be provided directly to an AI coding tool (Cursor) or used as a single source of truth during development.

---

## Architecture Overview

The application follows Clean Architecture with three distinct layers:

Presentation → Domain → Data

### Architecture Rules

- Presentation layer depends only on Domain
- Domain layer depends on nothing
- Data layer implements Domain contracts
- UI never directly communicates with API or database
- Business logic exists only in the Domain layer

---

## Tech Stack

- Flutter – UI framework
- flutter_bloc – State management
- Dio – Network client
- ZenQuotes API – Fetch random/daily quotes
- SQLite (sqflite) – Local persistence for favorite quotes
- share_plus – Share quotes

---

## Folder Structure

lib/
 ├── main.dart
 ├── app.dart
 ├── core/
 │    ├── error/
 │    │    └── failures.dart
 │    ├── usecase/
 │    │    └── usecase.dart
 │    ├── constants/
 │    │    └── app_constants.dart
 │    └── theme/
 │         └── app_theme.dart
 │
 ├── features/
 │    └── quotes/
 │         ├── data/
 │         │    ├── datasources/
 │         │    │    ├── quotes_remote_data_source.dart
 │         │    │    └── quotes_local_data_source.dart
 │         │    ├── models/
 │         │    │    └── quote_model.dart
 │         │    ├── repositories/
 │         │    │    └── quotes_repository_impl.dart
 │         │
 │         ├── domain/
 │         │    ├── entities/
 │         │    │    └── quote.dart
 │         │    ├── repositories/
 │         │    │    └── quotes_repository.dart
 │         │    └── usecases/
 │         │         ├── get_random_quote.dart
 │         │         ├── get_favorite_quotes.dart
 │         │         ├── save_favorite_quote.dart
 │         │         └── remove_favorite_quote.dart
 │         │
 │         ├── presentation/
 │         │    ├── bloc/
 │         │    │    ├── quotes_bloc.dart
 │         │    │    ├── quotes_event.dart
 │         │    │    └── quotes_state.dart
 │         │    ├── pages/
 │         │    │    ├── onboarding_page.dart
 │         │    │    ├── home_page.dart
 │         │    │    ├── favorites_page.dart
 │         │    │    ├── quote_detail_page.dart
 │         │    │    └── settings_page.dart
 │         │    └── widgets/
 │         │         ├── quote_card.dart
 │         │         ├── primary_button.dart
 │         │         └── bottom_nav.dart

---

## Application Entry

### main.dart

- Initialize Flutter bindings
- Initialize dependency injection
- Run the app

### app.dart

- Configure MaterialApp
- Apply themes
- Register BLoC providers
- Define navigation routes

---

## Core Layer

### core/error/failures.dart

Define reusable failure classes:
- NetworkFailure
- CacheFailure
- UnknownFailure

Used to standardize error handling across the app.

---

### core/usecase/usecase.dart

Base abstract class for all use cases.

Responsibilities:
- Enforce single responsibility
- Standardize execution pattern

---

### core/constants/app_constants.dart

Stores static configuration:
- ZenQuotes API base URL
- SQLite table names
- App-level constants

---

### core/theme/app_theme.dart

Defines:
- Light and dark themes
- Colors
- Typography
- Card and button styles


---

## Quotes Feature

The quotes feature contains all quote-related logic and UI.

---

## Domain Layer

### entities/quote.dart

Pure Dart entity representing a quote.

Fields:
- id
- content
- author

No JSON, Flutter, or database logic allowed.

---

### repositories/quotes_repository.dart

Defines the contract for quote operations:

- Fetch random quote
- Load favorite quotes
- Save favorite quote
- Remove favorite quote

No implementation details.

---

### Use Cases

Each use case represents exactly one business action.

- get_random_quote.dart  
  Fetches a random quote from the repository.

- get_favorite_quotes.dart  
  Retrieves saved favorite quotes.

- save_favorite_quote.dart  
  Persists a quote to local storage.

- remove_favorite_quote.dart  
  Deletes a quote from favorites.

Use cases are invoked only from BLoC.

---

## Data Layer

### models/quote_model.dart

Data Transfer Object (DTO).

Responsibilities:
- Parse API JSON
- Convert to and from domain entity
- Used only inside the data layer

---

### datasources/quotes_remote_data_source.dart

Responsibilities:
- Perform API calls using Dio
- Fetch random/daily quote from ZenQuotes API
- Handle network errors
- Return QuoteModel

---

### datasources/quotes_local_data_source.dart

Responsibilities:
- Store favorite quotes in SQLite
- Retrieve saved quotes
- Delete quotes by ID
- Ensure persistence across app restarts

---

### repositories/quotes_repository_impl.dart

Responsibilities:
- Implement QuotesRepository
- Coordinate between remote and local data sources
- Convert QuoteModel to Quote entity
- Hide data source details from the domain layer

---

## Presentation Layer

### BLoC

quotes_bloc.dart
- Handles UI events
- Executes use cases
- Emits UI states

---

### Events

quotes_event.dart

- FetchRandomQuote
- LoadFavorites
- SaveFavoriteQuote
- RemoveFavoriteQuote

---

### States

quotes_state.dart

- QuotesInitial
- QuotesLoading
- QuoteLoaded
- FavoritesLoaded
- QuotesError

UI must react only to emitted states.

---

## Pages

onboarding_page.dart  
- App introduction
- Get Started button

home_page.dart  
- Displays daily/random quote
- Favorite and share actions
- New Quote button

favorites_page.dart  
- List of saved quotes
- Remove from favorites
- Empty state UI

quote_detail_page.dart  
- Full-screen quote view
- Share and copy options

settings_page.dart  
- Theme toggle
- Font size selector
- App information

---

## Reusable Widgets

quote_card.dart  
- Displays quote text and author
- Favorite icon
- Share button
- Used across multiple screens

primary_button.dart  
- Common CTA button

bottom_nav.dart  
- Navigation between Home, Favorites, Settings

---

## Data Flow Examples

Fetch Random Quote:

UI → Bloc Event  
→ GetRandomQuote UseCase  
→ QuotesRepository  
→ RemoteDataSource (Dio → ZenQuotes API)  
→ QuoteModel → Quote  
→ UI State Update

---

Save Favorite Quote:

UI → Bloc Event  
→ SaveFavoriteQuote UseCase  
→ QuotesRepository  
→ LocalDataSource (SQLite)

---

## Sharing Quotes

- Use share_plus package
- Share quote text with author name
- Can be extended to image-based share cards if required

---

## Summary

- Clean Architecture ensures separation of concerns
- Domain layer is framework-independent
- BLoC ensures predictable and testable state
- Dio handles networking
- SQLite ensures reliable local persistence

This document should be followed strictly during implementation.
