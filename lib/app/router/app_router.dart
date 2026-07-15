import 'package:go_router/go_router.dart';

import '../../features/auth/domain/models/auth_notifier.dart';
import '../../features/auth/presentation/pages/login_page.dart';
import '../../features/auth/presentation/pages/register_page.dart';
import '../../features/auth/presentation/pages/splash_page.dart';
import '../../features/books/presentation/pages/book_detail_page.dart';
import '../../features/books/presentation/pages/catalog_page.dart';
import '../../features/profile/presentation/pages/profile_page.dart';
import '../../features/transactions/presentation/pages/active_loans_page.dart';
import '../../features/transactions/presentation/pages/history_page.dart';
import 'app_shell.dart';

final class AppRouteName {
  static const splash = 'splash';
  static const login = 'login';
  static const register = 'register';
  static const catalog = 'catalog';
  static const loans = 'loans';
  static const history = 'history';
  static const profile = 'profile';
  static const bookDetail = 'book-detail';
}

class AppRouter {
  AppRouter({required AuthNotifier authNotifier})
    : _authNotifier = authNotifier;

  final AuthNotifier _authNotifier;

  late final GoRouter router = GoRouter(
    refreshListenable: _authNotifier,
    initialLocation: '/splash',
    redirect: (context, state) {
      final location = state.matchedLocation;

      final isPublic = location == '/splash' ||
          location == '/login' ||
          location == '/register';

      final isAuthenticated = _authNotifier.isAuthenticated;

      if (!isAuthenticated) {
        if (!isPublic) {
          return '/login';
        }
      } else {
        if (location == '/login' || location == '/register') {
          return '/catalog';
        }
      }
      return null;
    },
    routes: [
      GoRoute(
        path: '/splash',
        name: AppRouteName.splash,
        builder: (context, state) => const SplashPage(),
      ),
      GoRoute(
        path: '/login',
        name: AppRouteName.login,
        builder: (context, state) => const LoginPage(),
      ),
      GoRoute(
        path: '/register',
        name: AppRouteName.register,
        builder: (context, state) => const RegisterPage(),
      ),
      StatefulShellRoute.indexedStack(
        builder: (context, state, navigationShell) {
          return AppShell(navigationShell: navigationShell);
        },
        branches: [
          StatefulShellBranch(
            routes: [
              GoRoute(
                path: '/catalog',
                name: AppRouteName.catalog,
                builder: (context, state) => const CatalogPage(),
              ),
            ],
          ),
          StatefulShellBranch(
            routes: [
              GoRoute(
                path: '/loans',
                name: AppRouteName.loans,
                builder: (context, state) => const ActiveLoansPage(),
              ),
            ],
          ),
          StatefulShellBranch(
            routes: [
              GoRoute(
                path: '/history',
                name: AppRouteName.history,
                builder: (context, state) => const HistoryPage(),
              ),
            ],
          ),
          StatefulShellBranch(
            routes: [
              GoRoute(
                path: '/profile',
                name: AppRouteName.profile,
                builder: (context, state) => const ProfilePage(),
              ),
            ],
          ),
        ],
      ),
      GoRoute(
        path: '/books/:bookId',
        name: AppRouteName.bookDetail,
        builder: (context, state) {
          final bookId = state.pathParameters['bookId'] ?? 'unknown';
          return BookDetailPage(bookId: bookId);
        },
      ),
    ],
  );
}
