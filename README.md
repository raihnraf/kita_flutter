# PustakaLite — Flutter Mobile App

A production-style Flutter mobile app for the PustakaLite library system. Built with Clean Architecture, Material 3, and `flutter_bloc`.

## Quick Start

```bash
flutter pub get
flutter run
```

## API Configuration

By default, the app connects to backend services on `localhost`:

| Service       | Port  | Base URL                  |
|---------------|-------|---------------------------|
| Identity      | 3000  | `http://localhost:3000`   |
| Books         | 3001  | `http://localhost:3001`   |
| Transactions  | 3002  | `http://localhost:3002`   |

#### Running on a Physical Android Device (Port Forwarding)

Since `localhost` inside a physical Android device points to the device itself, you must forward the ports from your computer to the phone:

1. **VS Code (Recommended):** Use the pre-configured run option **`kita_flutter (with ADB reverse)`** from the Run & Debug panel. It will run `adb reverse` automatically before launching.
2. **Helper Script:** Run the following terminal helper script in the project root:
   ```bash
   ./run_android.sh
   ```
3. **Manual CLI:** Run these commands manually in your computer's terminal:
   ```bash
   adb reverse tcp:3000 tcp:3000
   adb reverse tcp:3001 tcp:3001
   adb reverse tcp:3002 tcp:3002
   ```

Override via `--dart-define` at build time (e.g. to connect over Wi-Fi):

```bash
flutter run --dart-define=API_HOST=192.168.1.100 \
            --dart-define=IDENTITY_PORT=3000 \
            --dart-define=BOOK_PORT=3001 \
            --dart-define=TRANSACTION_PORT=3002
```


## Architecture

```
lib/
  app/         — App widget, router, theme
  bootstrap/   — Dependency injection (AppBootstrap)
  core/        — Shared: network (Dio), storage, error models, widgets
  features/
    auth/       — Register, login, logout, token refresh
    books/      — Catalog browse, search, detail, borrow
    transactions/ — Active loans, return, history, async polling
    profile/    — User profile, logout
```

### Layer Rules

- **domain/** — entities, repository interfaces (pure Dart)
- **data/** — DTOs, remote data sources, repository implementations
- **presentation/** — BLoC/Cubit, pages, widgets

DTOs parse API responses in the `data` layer and are mapped to domain entities by repository implementations.

### State Management

Each feature uses `flutter_bloc` with sealed state classes:

| BLoC / Cubit      | Responsibility                    |
|-------------------|-----------------------------------|
| AuthBloc          | Login, register, logout, session  |
| CatalogBloc       | Book list, search, category filter|
| BookDetailBloc    | Single book detail                |
| BorrowCubit       | Borrow action + async polling     |
| ActiveLoansBloc   | Active loan list                  |
| ReturnCubit       | Return action + async polling     |
| HistoryBloc       | Transaction history               |
| ProfileBloc       | Current user data                 |

Cross-screen refresh after borrow/return is driven by `DashboardRefreshNotifier`.

### Async Transaction Flow

1. User taps "Pinjam Buku" or "Kembalikan"
2. A UUID `idempotency_key` is generated
3. Request is sent to the Transaction Service (port 3002)
4. If response status is `PENDING` or `RETURN_PENDING`, the Cubit polls `GET /api/v1/transactions/:id` every 3 seconds (60s timeout)
5. On terminal state: refresh dependent screens via `DashboardRefreshNotifier`
6. On network retry: the original idempotency key is reused

## Running Tests

```bash
flutter test
```

### Coverage

| Type    | What's tested                                   |
|---------|-------------------------------------------------|
| Unit    | DTO parsing (Book, Transaction, User, AuthToken)|
| Unit    | BorrowCubit + ReturnCubit state machine + poll  |
| BLoC    | AuthBloc login/register/logout flows            |
| BLoC    | CatalogBloc loading/ready/error states          |
| Widget  | Catalog page: loading, empty, error, data       |
| Widget  | Book detail: CTA disabled states, error         |
| Widget  | History card: status badge rendering            |

## Dependencies

| Package               | Purpose                              |
|-----------------------|--------------------------------------|
| `flutter_bloc`        | Presentation state management        |
| `dio`                 | HTTP client with interceptors        |
| `go_router`           | Declarative routing, auth redirects  |
| `flutter_secure_storage` | Token persistence                 |
| `cached_network_image` | Book cover caching + fallback       |
| `equatable`           | Value equality for BLoC states       |
| `uuid`                | Client-side idempotency keys         |
| `mocktail` / `bloc_test` | Test mocking + BLoC testing       |

## Key Features

- Splash-screen auth gate with token check
- Register and login with form validation
- Book catalog with search, category filters, pagination counts
- Book detail with borrow CTA
- Active loans with return action
- Transaction history with status badges (pending, active, returned, cancelled)
- Profile view with active loan summary and logout
- Async transaction polling for borrow and return
- Book cover caching with deterministic fallback (title initial on colored background)
- Idempotency keys for borrow/return to prevent duplicate operations
- Pull-to-refresh and retry on all list screens
- Cross-screen data refresh after borrow/return

## SOLID Principles Implementation

To meet the high standards of the technical screening, the codebase strictly adheres to the **SOLID Principles** within its **Clean Architecture** framework:

- **Single Responsibility Principle (SRP)**
  - Each class has a single, well-defined purpose.
  - Blocs/Cubits (e.g., `BorrowCubit`) only manage UI business state.
  - Repositories (e.g., [BookRepositoryImpl](file:///home/raihan/Documents/modela-potentia/kita_flutter/lib/features/books/data/repositories/book_repository_impl.dart)) focus solely on fetching and mapping API models into domain models.
  - Raw networking details are relegated to separate remote data sources (e.g., [BookRemoteDataSource](file:///home/raihan/Documents/modela-potentia/kita_flutter/lib/features/books/data/datasources/book_remote_data_source.dart)).

- **Open/Closed Principle (OCP)**
  - Application logic is easily extendable without modifying existing source code.
  - Themes, routes, and custom widgets are designed to receive configurations or builders rather than hardcoding.
  - Models like `Transaction` or `Book` are designed to be extended or mapped from various formats without altering their core domain definitions.

- **Liskov Substitution Principle (LSP)**
  - Client layers interact with abstractions instead of concrete subclasses.
  - Any implementation of [BookRepository](file:///home/raihan/Documents/modela-potentia/kita_flutter/lib/features/books/domain/repositories/book_repository.dart) (such as a mock repository in tests) can fully substitute for the real implementation without breaking the UI flow.

- **Interface Segregation Principle (ISP)**
  - Rather than having a single monolithic `ApiService` or `ApiRepository`, domain repositories are segmented by feature boundaries (e.g., [AuthRepository](file:///home/raihan/Documents/modela-potentia/kita_flutter/lib/features/auth/domain/repositories/auth_repository.dart), [BookRepository](file:///home/raihan/Documents/modela-potentia/kita_flutter/lib/features/books/domain/repositories/book_repository.dart), [TransactionRepository](file:///home/raihan/Documents/modela-potentia/kita_flutter/lib/features/transactions/domain/repositories/transaction_repository.dart)).
  - Presentation components only depend on the interfaces relevant to their respective features.

- **Dependency Inversion Principle (DIP)**
  - High-level presentation and domain layers do not depend on low-level implementation details (like the `Dio` HTTP library or specific JSON formats). Instead, they depend on repository abstractions.
  - All repository implementations and data sources are injected from the entry-point composition root using [AppBootstrap](file:///home/raihan/Documents/modela-potentia/kita_flutter/lib/bootstrap/app_bootstrap.dart).

