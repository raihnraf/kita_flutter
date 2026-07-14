# PustakaLite — Flutter Mobile App

A production-style Flutter mobile app for the PustakaLite library system. Built with Clean Architecture, Material 3, and `flutter_bloc`.

## Quick Start

```bash
flutter pub get
flutter run
```

## Backend Setup

This frontend connects to three backend microservices. See [README_BE.md](./README_BE.md) for backend setup instructions.

### API Configuration

By default, the app connects to backend services on `localhost`:

| Service       | Port  | Base URL                  |
|---------------|-------|---------------------------|
| Identity      | 3000  | `http://localhost:3000`   |
| Books         | 3001  | `http://localhost:3001`   |
| Transactions  | 3002  | `http://localhost:3002`   |

Override via `--dart-define` at build time:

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
