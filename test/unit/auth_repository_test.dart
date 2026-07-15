import 'package:flutter_test/flutter_test.dart';
import 'package:kita_flutter/core/storage/secure_storage_service.dart';
import 'package:kita_flutter/core/error/app_exception.dart';
import 'package:kita_flutter/features/auth/data/repositories/auth_repository_impl.dart';
import 'package:kita_flutter/features/auth/data/datasources/auth_remote_data_source.dart';
import 'package:kita_flutter/features/auth/data/dto/auth_token_dto.dart';
import 'package:mocktail/mocktail.dart';

class MockAuthRemoteDataSource extends Mock implements AuthRemoteDataSource {}
class MockSecureStorageService extends Mock implements SecureStorageService {}

void main() {
  late AuthRepositoryImpl authRepository;
  late MockAuthRemoteDataSource remoteDataSource;
  late MockSecureStorageService storageService;

  setUp(() {
    remoteDataSource = MockAuthRemoteDataSource();
    storageService = MockSecureStorageService();
    authRepository = AuthRepositoryImpl(
      remoteDataSource: remoteDataSource,
      storageService: storageService,
    );
  });

  group('AuthRepository', () {
    group('isAuthenticated', () {
      test('returns true when token exists and is valid', () async {
        when(() => storageService.readAccessToken())
            .thenAnswer((_) async => 'valid-token');
        when(() => remoteDataSource.validateToken())
            .thenAnswer((_) async {});

        final result = await authRepository.isAuthenticated();

        expect(result, isTrue);
        verify(() => remoteDataSource.validateToken()).called(1);
      });

      test('returns false when token exists but is invalid (AuthException)', () async {
        when(() => storageService.readAccessToken())
            .thenAnswer((_) async => 'expired-token');
        when(() => remoteDataSource.validateToken())
            .thenThrow(const AuthException('Sesi telah berakhir'));

        final result = await authRepository.isAuthenticated();

        expect(result, isFalse);
        verify(() => remoteDataSource.validateToken()).called(1);
      });

      test('rethrows NetworkException when network is down', () async {
        when(() => storageService.readAccessToken())
            .thenAnswer((_) async => 'valid-token');
        when(() => remoteDataSource.validateToken())
            .thenThrow(const NetworkException('Gagal terhubung ke server'));

        expect(
          () => authRepository.isAuthenticated(),
          throwsA(isA<NetworkException>()),
        );
      });

      test('returns false when token is null', () async {
        when(() => storageService.readAccessToken())
            .thenAnswer((_) async => null);

        final result = await authRepository.isAuthenticated();

        expect(result, isFalse);
        verifyNever(() => remoteDataSource.validateToken());
      });

      test('returns false when token is empty', () async {
        when(() => storageService.readAccessToken())
            .thenAnswer((_) async => '');

        final result = await authRepository.isAuthenticated();

        expect(result, isFalse);
        verifyNever(() => remoteDataSource.validateToken());
      });
    });

    group('login', () {
      test('stores access and refresh tokens on success', () async {
        when(() => remoteDataSource.login(
              email: 'test@mail.com',
              password: 'pass123',
            )).thenAnswer((_) async => const AuthTokenDTO(
                  accessToken: 'access-abc',
                  refreshToken: 'refresh-xyz',
                ));
        when(() => storageService.writeAccessToken('access-abc'))
            .thenAnswer((_) async {});
        when(() => storageService.writeRefreshToken('refresh-xyz'))
            .thenAnswer((_) async {});

        await authRepository.login('test@mail.com', 'pass123');

        verify(() => storageService.writeAccessToken('access-abc')).called(1);
        verify(() => storageService.writeRefreshToken('refresh-xyz'))
            .called(1);
      });

      test('stores only access token when refresh token is null', () async {
        when(() => remoteDataSource.login(
              email: 'test@mail.com',
              password: 'pass123',
            )).thenAnswer((_) async => const AuthTokenDTO(
                  accessToken: 'access-abc',
                ));
        when(() => storageService.writeAccessToken('access-abc'))
            .thenAnswer((_) async {});

        await authRepository.login('test@mail.com', 'pass123');

        verify(() => storageService.writeAccessToken('access-abc')).called(1);
        verifyNever(() => storageService.writeRefreshToken(any()));
      });
    });

    group('register', () {
      test('calls remote data source with correct parameters', () async {
        when(() => remoteDataSource.register(
              fullName: 'Budi',
              email: 'budi@mail.com',
              password: 'pass123',
            )).thenAnswer((_) async {});

        await authRepository.register('Budi', 'budi@mail.com', 'pass123');

        verify(() => remoteDataSource.register(
              fullName: 'Budi',
              email: 'budi@mail.com',
              password: 'pass123',
            )).called(1);
      });
    });

    group('logout', () {
      test('sends logout request and clears session', () async {
        when(() => storageService.readRefreshToken())
            .thenAnswer((_) async => 'refresh-xyz');
        when(() => remoteDataSource.logout('refresh-xyz'))
            .thenAnswer((_) async {});
        when(() => storageService.clearSession()).thenAnswer((_) async {});

        await authRepository.logout();

        verify(() => remoteDataSource.logout('refresh-xyz')).called(1);
        verify(() => storageService.clearSession()).called(1);
      });

      test('clears session even when logout request fails', () async {
        when(() => storageService.readRefreshToken())
            .thenAnswer((_) async => 'refresh-xyz');
        when(() => remoteDataSource.logout('refresh-xyz'))
            .thenThrow(Exception('Network error'));
        when(() => storageService.clearSession()).thenAnswer((_) async {});

        await authRepository.logout();

        verify(() => storageService.clearSession()).called(1);
      });

      test('clears session even when no refresh token exists', () async {
        when(() => storageService.readRefreshToken())
            .thenAnswer((_) async => null);
        when(() => storageService.clearSession()).thenAnswer((_) async {});

        await authRepository.logout();

        verifyNever(() => remoteDataSource.logout(any()));
        verify(() => storageService.clearSession()).called(1);
      });
    });
  });
}
