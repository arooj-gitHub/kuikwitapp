# Clean Architecture Implementation

This Flutter project has been restructured according to Clean Architecture principles. The architecture follows Uncle Bob's Clean Architecture guidelines with clear separation of concerns.

## Project Structure

```
lib/
├── core/                           # Core utilities and shared functionality
│   ├── constants/                  # App-wide constants
│   │   └── app_constants.dart     # API endpoints, colors, keys, etc.
│   ├── di/                        # Dependency injection
│   │   └── injection_container.dart
│   ├── errors/                    # Error handling
│   │   └── failures.dart          # Custom failure classes
│   ├── network/                   # Network utilities
│   │   └── network_info.dart      # Connectivity checking
│   ├── usecases/                  # Base use case classes
│   │   └── usecase.dart           # Abstract use case interface
│   └── utils/                     # Utility functions
│       └── helper_functions.dart  # App helper functions
│
├── data/                          # Data layer
│   ├── datasources/               # Data sources (API, Local storage)
│   │   ├── facebook_local_datasource.dart
│   │   └── facebook_remote_datasource.dart
│   ├── models/                    # Data models (JSON serialization)
│   │   ├── facebook_page_model.dart
│   │   └── user_model.dart
│   └── repositories/              # Repository implementations
│       └── facebook_repository_impl.dart
│
├── domain/                        # Domain layer (Business logic)
│   ├── entities/                  # Business entities
│   │   ├── facebook_page.dart
│   │   └── user.dart
│   ├── repositories/              # Repository interfaces
│   │   ├── auth_repository.dart
│   │   └── facebook_repository.dart
│   └── usecases/                  # Use cases (Business logic)
│       └── facebook/
│           ├── authenticate_with_facebook.dart
│           ├── connect_facebook_page.dart
│           └── get_facebook_pages.dart
│
└── presentation/                  # Presentation layer (UI)
    ├── pages/                     # Screen widgets
    │   ├── auth_screens/          # Authentication screens
    │   ├── chats/                 # Chat-related screens
    │   ├── facebook_integration_screen.dart
    │   ├── home_screen.dart
    │   └── ...                    # Other screens
    ├── providers/                 # State management (Provider pattern)
    │   └── facebook_provider.dart
    └── widgets/                   # Reusable UI widgets
        ├── custom_app_bar.dart
        ├── custom_text_field.dart
        ├── error_widget.dart
        └── loading_widget.dart
```

## Architecture Layers

### 1. Core Layer
- **Constants**: App-wide constants, API endpoints, colors
- **Errors**: Custom failure classes for error handling
- **Network**: Network connectivity utilities
- **DI**: Dependency injection setup using GetIt
- **Use Cases**: Base use case interface

### 2. Domain Layer (Business Logic)
- **Entities**: Pure Dart classes representing business objects
- **Repositories**: Abstract interfaces defining data operations
- **Use Cases**: Business logic implementations

### 3. Data Layer (Data Management)
- **Data Sources**: Local and remote data sources
- **Models**: Data models with JSON serialization
- **Repository Implementations**: Concrete implementations of repository interfaces

### 4. Presentation Layer (UI)
- **Pages**: Screen widgets and UI components
- **Providers**: State management using Provider pattern
- **Widgets**: Reusable UI components

## Dependencies Flow

The dependency rule is strictly followed:
- **Presentation** → **Domain** (Use cases and entities)
- **Domain** → **Data** (Repository interfaces)
- **Data** → **Core** (Utilities and constants)

## Key Features Implemented

### Facebook Integration
- **Authentication**: Facebook OAuth integration
- **Page Management**: Connect/disconnect Facebook pages
- **Local Storage**: Offline support with SharedPreferences
- **Error Handling**: Comprehensive error management

### State Management
- **Provider Pattern**: Used for state management
- **Dependency Injection**: GetIt for dependency management
- **Separation of Concerns**: Clear separation between UI and business logic

## Dependencies Added

```yaml
dependencies:
  provider: ^6.1.2          # State management
  dartz: ^0.10.1            # Functional programming (Either type)
  equatable: ^2.0.5         # Value equality
  connectivity_plus: ^6.0.5 # Network connectivity
  get_it: ^7.6.7           # Dependency injection
  http: ^1.2.1             # HTTP requests
```

## Benefits of This Architecture

1. **Testability**: Each layer can be tested independently
2. **Maintainability**: Clear separation of concerns
3. **Scalability**: Easy to add new features
4. **Flexibility**: Can change data sources without affecting business logic
5. **SOLID Principles**: Follows Single Responsibility and Dependency Inversion principles

## Usage Example

```dart
// In a widget
Consumer<FacebookProvider>(
  builder: (context, provider, child) {
    return ElevatedButton(
      onPressed: () => provider.authenticateWithFacebook(),
      child: Text('Connect to Facebook'),
    );
  },
)
```

## Next Steps

1. Add more use cases for other features
2. Implement proper error handling UI
3. Add unit tests for each layer
4. Implement caching strategies
5. Add more data sources as needed
