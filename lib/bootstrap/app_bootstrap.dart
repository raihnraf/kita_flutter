import 'package:flutter/widgets.dart';

import '../app/app.dart';
import '../app/router/app_router.dart';
import '../core/network/api_client.dart';
import '../core/network/auth_interceptor.dart';
import '../core/network/backend_environment.dart';
import '../core/storage/secure_storage_service.dart';
import '../features/auth/data/datasources/auth_remote_data_source.dart';
import '../features/auth/data/repositories/auth_repository_impl.dart';
import '../core/auth/auth_state_notifier.dart';
import '../features/auth/domain/repositories/auth_repository.dart';
import '../features/books/data/datasources/book_remote_data_source.dart';
import '../features/books/data/repositories/book_repository_impl.dart';
import '../features/books/domain/repositories/book_repository.dart';
import '../features/profile/data/datasources/profile_remote_data_source.dart';
import '../features/profile/data/repositories/profile_repository_impl.dart';
import '../features/profile/domain/repositories/profile_repository.dart';
import '../features/transactions/data/datasources/transaction_remote_data_source.dart';
import '../features/transactions/data/repositories/transaction_repository_impl.dart';
import '../features/transactions/domain/repositories/transaction_repository.dart';
import '../core/utils/dashboard_refresh_notifier.dart';

class AppBootstrap {
  AppBootstrap._({
    required this.environment,
    required this.authNotifier,
    required this.authRepository,
    required this.profileRepository,
    required this.bookRepository,
    required this.transactionRepository,
    required this.dashboardRefreshNotifier,
    required this.appRouter,
    required this.secureStorageService,
  });

  factory AppBootstrap.create() {
    final environment = BackendEnvironment.fromDartDefine();
    final storageService = SecureStorageService();
    final authNotifier = AuthStateNotifier();

    final apiClient = _createApiClient(
      environment: environment,
      storageService: storageService,
    );

    final authRemoteDataSource = AuthRemoteDataSourceImpl(
      apiClient: apiClient,
    );
    apiClient.dio.interceptors.whereType<AuthInterceptor>().first.tokenRefreshHandler =
        authRemoteDataSource.refreshToken;
    final authRepository = AuthRepositoryImpl(
      remoteDataSource: authRemoteDataSource,
      storageService: storageService,
    );

    final bookRemoteDataSource = BookRemoteDataSourceImpl(
      apiClient: apiClient,
    );
    final bookRepository = BookRepositoryImpl(
      remoteDataSource: bookRemoteDataSource,
    );

    final transactionRemoteDataSource = TransactionRemoteDataSourceImpl(
      apiClient: apiClient,
    );
    final transactionRepository = TransactionRepositoryImpl(
      remoteDataSource: transactionRemoteDataSource,
    );

    final profileRemoteDataSource = ProfileRemoteDataSourceImpl(
      apiClient: apiClient,
    );
    final profileRepository = ProfileRepositoryImpl(
      remoteDataSource: profileRemoteDataSource,
      transactionRemoteDataSource: transactionRemoteDataSource,
    );

    final dashboardRefreshNotifier = DashboardRefreshNotifier();

    return AppBootstrap._(
      environment: environment,
      authNotifier: authNotifier,
      authRepository: authRepository,
      profileRepository: profileRepository,
      bookRepository: bookRepository,
      transactionRepository: transactionRepository,
      dashboardRefreshNotifier: dashboardRefreshNotifier,
      appRouter: AppRouter(authNotifier: authNotifier),
      secureStorageService: storageService,
    );
  }

  factory AppBootstrap.forTesting() {
    const environment = BackendEnvironment();
    final storageService = SecureStorageService();
    final authNotifier = AuthStateNotifier();

    final apiClient = _createApiClient(
      environment: environment,
      storageService: storageService,
    );

    final authRemoteDataSource = AuthRemoteDataSourceImpl(
      apiClient: apiClient,
    );
    apiClient.dio.interceptors.whereType<AuthInterceptor>().first.tokenRefreshHandler =
        authRemoteDataSource.refreshToken;
    final authRepository = AuthRepositoryImpl(
      remoteDataSource: authRemoteDataSource,
      storageService: storageService,
    );

    final bookRemoteDataSource = BookRemoteDataSourceImpl(
      apiClient: apiClient,
    );
    final bookRepository = BookRepositoryImpl(
      remoteDataSource: bookRemoteDataSource,
    );

    final transactionRemoteDataSource = TransactionRemoteDataSourceImpl(
      apiClient: apiClient,
    );
    final transactionRepository = TransactionRepositoryImpl(
      remoteDataSource: transactionRemoteDataSource,
    );

    final profileRemoteDataSource = ProfileRemoteDataSourceImpl(
      apiClient: apiClient,
    );
    final profileRepository = ProfileRepositoryImpl(
      remoteDataSource: profileRemoteDataSource,
      transactionRemoteDataSource: transactionRemoteDataSource,
    );

    final dashboardRefreshNotifier = DashboardRefreshNotifier();

    return AppBootstrap._(
      environment: environment,
      authNotifier: authNotifier,
      authRepository: authRepository,
      profileRepository: profileRepository,
      bookRepository: bookRepository,
      transactionRepository: transactionRepository,
      dashboardRefreshNotifier: dashboardRefreshNotifier,
      appRouter: AppRouter(authNotifier: authNotifier),
      secureStorageService: storageService,
    );
  }

  static ApiClient _createApiClient({
    required BackendEnvironment environment,
    required SecureStorageService storageService,
  }) {
    return ApiClient(
      environment: environment,
      interceptors: [
        AuthInterceptor(
          storageService: storageService,
        ),
      ],
    );
  }

  final BackendEnvironment environment;
  final AuthStateNotifier authNotifier;
  final AuthRepository authRepository;
  final ProfileRepository profileRepository;
  final BookRepository bookRepository;
  final TransactionRepository transactionRepository;
  final DashboardRefreshNotifier dashboardRefreshNotifier;
  final AppRouter appRouter;
  final SecureStorageService secureStorageService;

  Widget createApp() {
    return PustakaLiteApp(
      authNotifier: authNotifier,
      authRepository: authRepository,
      profileRepository: profileRepository,
      bookRepository: bookRepository,
      transactionRepository: transactionRepository,
      dashboardRefreshNotifier: dashboardRefreshNotifier,
      appRouter: appRouter,
    );
  }

  Future<void> dispose() async {
    await secureStorageService.dispose();
  }
}
