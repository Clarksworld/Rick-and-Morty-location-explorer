# Rick and Morty: Multiverse Explorer

A Flutter application for exploring locations in the Rick and Morty universe, built with scalability and performance in mind.

## 🚀 Architecture & Decisions

### State Management: Riverpod
I chose **Riverpod** for state management because:
- **Compile-time safety**: It catches provider-related errors during development rather than at runtime.
- **Testability**: Providers are easily overridden for unit and widget testing.
- **Asynchronous handling**: Its `AsyncValue` type makes handling Loading, Data, and Error states incredibly clean.

### Patterns: Clean Architecture (Simplified)
The project is structured into features (Locations, Residents) with clear separation:
- **Presentation**: UI Widgets and Providers.
- **Domain/Data**: Models and Repositories for data fetching and caching.

### Local Caching
The app uses `shared_preferences` to store the latest successful fetch of the primary location list. When the API is unreachable, the app falls back to this cache and displays a "last updated" banner to the user.

## 🛠️ Setup & Running

1. **Install Dependencies**:
   ```bash
   flutter pub get
   ```

2. **Run Tests**:
   ```bash
   flutter test
   ```

3. **Run the App**:
   ```bash
   flutter run
   ```

## 🖥️ Desktop Support
The app is fully compatible with macOS and Windows. On larger screens, the layout adapts to use wider grid columns and optimized spacing for a "terminal" aesthetic.
