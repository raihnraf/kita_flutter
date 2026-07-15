import 'package:bloc_test/bloc_test.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:kita_flutter/features/auth/data/datasources/auth_remote_data_source.dart';
import 'package:kita_flutter/features/auth/data/dto/auth_token_dto.dart';
import 'package:kita_flutter/features/auth/data/repositories/auth_repository_impl.dart';
import 'package:kita_flutter/features/auth/presentation/bloc/auth_bloc.dart';
import 'package:kita_flutter/features/auth/domain/repositories/auth_repository.dart';
import 'package:kita_flutter/core/storage/secure_storage_service.dart';
import 'package:kita_flutter/core/error/app_exception.dart';
import 'package:mocktail/mocktail.dart';

class MockAuthRemoteDataSource extends Mock implements AuthRemoteDataSource {}
class MockSecureStorageService extends Mock implements SecureStorageService {}

void main() {
  late AuthRepository authRepository;
  late MockAuthRemoteDataSource remoteDataSource;
  late MockSecureStorageService storageService;

  setUp(() {
    remoteDataSource = MockAuthRemoteDataSource();
    storageService = MockSecureStorageService();
    when(() => storageService.onSessionExpired).thenAnswer((_) => const Stream.empty());
    authRepository = AuthRepositoryImpl(
      remoteDataSource: remoteDataSource,
      storageService: storageService,
    );
  });

  group('AuthBloc', () {
    blocTest<AuthBloc, AuthState>(
      'emits [Authenticated] on successful login',
      setUp: () {
        when(() => storageService.readAccessToken()).thenAnswer((_) async => null);
        when(() => remoteDataSource.login(
              email: 'test@mail.com',
              password: 'pass123',
            )).thenAnswer((_) async => const AuthTokenDTO(
                  accessToken: 'token-abc',
                  refreshToken: 'refresh-xyz',
                ));
        when(() => storageService.writeAccessToken(any())).thenAnswer((_) async {});
        when(() => storageService.writeRefreshToken(any())).thenAnswer((_) async {});
      },
      build: () => AuthBloc(authRepository: authRepository),
      act: (bloc) => bloc.add(const AuthLoginRequested(
            email: 'test@mail.com',
            password: 'pass123',
          )),
      expect: () => [
        isA<AuthLoading>(),
        isA<Authenticated>(),
      ],
    );

    blocTest<AuthBloc, AuthState>(
      'emits [AuthError] on failed login',
      setUp: () {
        when(() => storageService.readAccessToken()).thenAnswer((_) async => null);
        when(() => remoteDataSource.login(
              email: any(named: 'email'),
              password: any(named: 'password'),
            )).thenThrow(Exception('Invalid credentials'));
      },
      build: () => AuthBloc(authRepository: authRepository),
      act: (bloc) => bloc.add(const AuthLoginRequested(
            email: 'bad@mail.com',
            password: 'wrong',
          )),
      expect: () => [
        isA<AuthLoading>(),
        isA<AuthError>(),
      ],
    );

    blocTest<AuthBloc, AuthState>(
      'emits [Unauthenticated] on logout',
      setUp: () {
        when(() => storageService.readRefreshToken()).thenAnswer((_) async => 'refresh-xyz');
        when(() => remoteDataSource.logout(any())).thenAnswer((_) async {});
        when(() => storageService.clearSession()).thenAnswer((_) async {});
      },
      build: () => AuthBloc(authRepository: authRepository),
      seed: () => const Authenticated(),
      act: (bloc) => bloc.add(const AuthLogoutRequested()),
      expect: () => [
        isA<AuthLoading>(),
        isA<Unauthenticated>(),
      ],
    );

    blocTest<AuthBloc, AuthState>(
      'emits [Authenticated] on successful register',
      setUp: () {
        when(() => storageService.readAccessToken()).thenAnswer((_) async => null);
        when(() => remoteDataSource.register(
              fullName: 'Budi',
              email: 'budi@mail.com',
              password: 'pass123',
            )).thenAnswer((_) async {});
      },
      build: () => AuthBloc(authRepository: authRepository),
      act: (bloc) => bloc.add(const AuthRegisterRequested(
            fullName: 'Budi',
            email: 'budi@mail.com',
            password: 'pass123',
          )),
      expect: () => [
        isA<AuthLoading>(),
        isA<RegisterSuccess>(),
      ],
    );

    blocTest<AuthBloc, AuthState>(
      'emits [AuthLoading, AuthError] when auth check encounters a connection error',
      setUp: () {
        when(() => storageService.readAccessToken()).thenAnswer((_) async => 'some-token');
        when(() => remoteDataSource.validateToken())
            .thenThrow(const NetworkException('Gagal terhubung ke server'));
      },
      build: () => AuthBloc(authRepository: authRepository),
      act: (bloc) => bloc.add(const AuthCheckRequested()),
      expect: () => [
        isA<AuthLoading>(),
        isA<AuthError>().having(
          (s) => s.message,
          'message',
          'Gagal terhubung ke server',
        ),
      ],
    );
  });
}
