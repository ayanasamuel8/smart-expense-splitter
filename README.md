# Smart Expense Splitter

A polished Flutter application that helps users split bills among friends and see who owes what. Built with Clean Architecture and production-quality code practices, suitable for a portfolio showcase.

![Flutter](https://img.shields.io/badge/Flutter-3.8+-blue.svg)
![Dart](https://img.shields.io/badge/Dart-3.0+-blue.svg)
![License](https://img.shields.io/badge/license-MIT-green.svg)

## 📱 Features

### Core Features
- ✅ **Add Expenses** - Create bills with name and total amount
- ✅ **Manage Participants** - Add/remove participants dynamically
- ✅ **Split Types**
  - Equal split (divide equally among all)
  - Custom split (manual amount per participant)
- ✅ **Summary View** - Clear breakdown of who owes what
- ✅ **Expense History** - View and manage past expenses locally

### Optional Enhancements
- 🌙 **Dark Mode** - Full theme support with system preference detection
- 💾 **Persistent History** - Save expenses locally using SharedPreferences
- 📤 **Export Functionality** - Share expense summary as plain text

## 🏗️ Architecture

This project follows **Clean Architecture** principles with a feature-based structure:

```
lib/
├── core/                          # Shared core functionality
│   ├── error/                     # Failure classes
│   ├── theme/                     # App theming
│   └── utils/                     # Utility functions
│
├── features/
│   └── expense_splitter/
│       ├── data/                  # Data layer
│       │   ├── datasources/       # Local data sources
│       │   ├── models/            # Data models with JSON
│       │   └── repositories/      # Repository implementations
│       │
│       ├── domain/                # Domain layer (framework-independent)
│       │   ├── entities/          # Business entities
│       │   ├── repositories/      # Repository interfaces
│       │   └── usecases/          # Business logic
│       │
│       └── presentation/          # Presentation layer
│           ├── providers/         # State management
│           ├── pages/             # Screen widgets
│           └── widgets/           # Reusable components
│
├── injection_container.dart       # Dependency injection
└── main.dart                      # App entry point
```

### Architecture Diagram

```
┌─────────────────────────────────────────────────────┐
│                 Presentation Layer                   │
│  (UI, Widgets, Pages, State Management)             │
│                     ↓ uses                          │
│                 Domain Layer                         │
│  (Entities, Use Cases, Repository Interfaces)       │
│                     ↑ implements                    │
│                  Data Layer                          │
│  (Data Sources, Models, Repository Implementations) │
└─────────────────────────────────────────────────────┘
```

### Key Architectural Decisions

| Aspect | Decision | Rationale |
|--------|----------|-----------|
| **State Management** | Provider + ChangeNotifier | Simple, performant, and well-suited for this app size |
| **Dependency Injection** | GetIt | Centralized service locator pattern |
| **Local Storage** | SharedPreferences | Lightweight key-value storage, perfect for this use case |
| **Functional Programming** | Dartz (Either) | Type-safe error handling |
| **Testing** | Mocktail | Clean mocking syntax for unit tests |

## 📦 Tech Stack

- **Flutter** - Cross-platform UI framework
- **Dart** - Programming language
- **Provider** - State management
- **GetIt** - Dependency injection
- **Equatable** - Value equality
- **SharedPreferences** - Local storage
- **UUID** - Unique ID generation
- **Dartz** - Functional programming (Either type)
- **Mocktail** - Testing mocks
- **Material 3** - Modern UI design

## 🚀 Getting Started

### Prerequisites

- Flutter SDK 3.8 or higher
- Dart SDK 3.0 or higher
- Android Studio / VS Code / IntelliJ IDEA
- An emulator or physical device

### Installation

1. **Clone the repository**
   ```bash
   git clone https://github.com/yourusername/smart-expense-splitter.git
   cd smart-expense-splitter
   ```

2. **Install dependencies**
   ```bash
   flutter pub get
   ```

3. **Run the app**
   ```bash
   flutter run
   ```

### Building for Production

```bash
# Android
flutter build apk --release

# iOS
flutter build ios --release

# Web
flutter build web --release
```

## 🧪 Testing

The project includes comprehensive tests covering different layers:

### Run All Tests
```bash
flutter test
```

### Test Coverage
- **Use Case Tests** - Business logic validation
- **Repository Tests** - Data layer with mocked data sources
- **Provider Tests** - State management and state transitions
- **Widget Tests** - UI component behavior

### Run Tests with Coverage
```bash
flutter test --coverage
```

## 📸 Screenshots

### Light Mode
![Add Expense Screen](screenshots/add_expense_light.png)
*Add a new expense with participants*

![Summary Screen](screenshots/summary_light.png)
*View detailed breakdown of who owes what*

![History Screen](screenshots/history_light.png)
*Browse expense history*

### Dark Mode
![Add Expense Dark](screenshots/add_expense_dark.png)
![Summary Dark](screenshots/summary_dark.png)
![History Dark](screenshots/history_dark.png)

> **Note:** Screenshots to be added during deployment

## 🎯 Code Quality

This project emphasizes:
- ✅ Clean Architecture principles
- ✅ SOLID principles
- ✅ Separation of concerns
- ✅ Proper error handling
- ✅ Comprehensive testing
- ✅ Type safety
- ✅ Clear naming conventions
- ✅ Minimal comments (self-documenting code)

## 🔮 Future Improvements

Potential enhancements for the app:
- [ ] Multiple currency support
- [ ] Group expenses (track expenses across multiple events)
- [ ] Payment tracking (mark who has paid)
- [ ] Receipt photo attachment
- [ ] Cloud sync with Firebase
- [ ] Split by percentage
- [ ] Unequal split suggestions based on ordering
- [ ] Integration with payment apps
- [ ] Export to PDF
- [ ] Multi-language support

## 📝 License

This project is licensed under the MIT License - see the [LICENSE](LICENSE) file for details.

## 👨‍💻 Author

**Your Name**
- GitHub: [@yourusername](https://github.com/yourusername)
- LinkedIn: [Your LinkedIn](https://linkedin.com/in/yourprofile)
- Portfolio: [yourportfolio.com](https://yourportfolio.com)

## 🙏 Acknowledgments

- Flutter team for the amazing framework
- Clean Architecture concepts by Robert C. Martin
- Material Design 3 guidelines
- Open source community

---

Made with ❤️ using Flutter
