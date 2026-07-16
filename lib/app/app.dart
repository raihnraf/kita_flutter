import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:provider/provider.dart' show ChangeNotifierProvider, MultiProvider;

import '../core/auth/auth_state_notifier.dart';
import '../features/auth/domain/repositories/auth_repository.dart';
import '../features/auth/presentation/bloc/auth_bloc.dart';
import '../features/books/domain/repositories/book_repository.dart';
import '../features/profile/domain/repositories/profile_repository.dart';
import '../features/transactions/domain/repositories/transaction_repository.dart';
import '../core/utils/dashboard_refresh_notifier.dart';
import 'router/app_router.dart';
import 'theme/app_theme.dart';

class PustakaLiteApp extends StatefulWidget {
  const PustakaLiteApp({
    required this.authNotifier,
    required this.authRepository,
    required this.profileRepository,
    required this.bookRepository,
    required this.transactionRepository,
    required this.appRouter,
    required this.dashboardRefreshNotifier,
    super.key,
  });

  final AuthStateNotifier authNotifier;
  final AuthRepository authRepository;
  final ProfileRepository profileRepository;
  final BookRepository bookRepository;
  final TransactionRepository transactionRepository;
  final AppRouter appRouter;
  final DashboardRefreshNotifier dashboardRefreshNotifier;

  @override
  State<PustakaLiteApp> createState() => _PustakaLiteAppState();
}

class _PustakaLiteAppState extends State<PustakaLiteApp> {
  late final AuthBloc _authBloc;

  @override
  void initState() {
    super.initState();
    _authBloc = AuthBloc(authRepository: widget.authRepository);
  }

  @override
  void dispose() {
    _authBloc.close();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return MultiProvider(
      providers: [
        RepositoryProvider<AuthRepository>.value(
          value: widget.authRepository,
        ),
        RepositoryProvider<ProfileRepository>.value(
          value: widget.profileRepository,
        ),
        RepositoryProvider<BookRepository>.value(
          value: widget.bookRepository,
        ),
        RepositoryProvider<TransactionRepository>.value(
          value: widget.transactionRepository,
        ),
        ChangeNotifierProvider<DashboardRefreshNotifier>.value(
          value: widget.dashboardRefreshNotifier,
        ),
      ],
      child: BlocProvider<AuthBloc>.value(
        value: _authBloc,
        child: BlocListener<AuthBloc, AuthState>(
          listener: (_, state) {
            widget.authNotifier.isAuthenticated = state is Authenticated;
          },
          child: MaterialApp.router(
            title: 'PustakaLite',
            debugShowCheckedModeBanner: false,
            theme: AppTheme.light(),
            routerConfig: widget.appRouter.router,
          ),
        ),
      ),
    );
  }
}
