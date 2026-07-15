import 'package:flutter_test/flutter_test.dart';
import 'package:kita_flutter/core/storage/secure_storage_service.dart';
import 'package:kita_flutter/features/auth/data/datasources/auth_remote_data_source.dart';
import 'package:kita_flutter/features/auth/data/dto/auth_token_dto.dart';
import 'package:kita_flutter/features/auth/data/repositories/auth_repository_impl.dart';
import 'package:kita_flutter/features/auth/domain/repositories/auth_repository.dart';
import 'package:kita_flutter/features/auth/presentation/bloc/auth_bloc.dart';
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

  test('full auth lifecycle: register → login → check session → logout', () async {
    final bloc = AuthBloc(authRepository: authRepository);
    final states = <AuthState>[];
    bloc.stream.listen(states.add);

    when(() => remoteDataSource.register(
          fullName: 'Budi',
          email: 'budi@mail.com',
          password: 'pass123',
        )).thenAnswer((_) async {});

    bloc.add(const AuthRegisterRequested(
      fullName: 'Budi',
      email: 'budi@mail.com',
      password: 'pass123',
    ));
    await Future.delayed(Duration.zero);

    expect(states.last, isA<RegisterSuccess>());

    when(() => storageService.readAccessToken())
        .thenAnswer((_) async => null);

    when(() => remoteDataSource.login(
          email: 'budi@mail.com',
          password: 'pass123',
        )).thenAnswer((_) async => const AuthTokenDTO(
              accessToken: 'access-token',
              refreshToken: 'refresh-token',
            ));
    when(() => storageService.writeAccessToken(any())).thenAnswer((_) async {});
    when(() => storageService.writeRefreshToken(any()))
        .thenAnswer((_) async {});

    bloc.add(const AuthLoginRequested(
      email: 'budi@mail.com',
      password: 'pass123',
    ));
    await Future.delayed(Duration.zero);

    expect(states.last, isA<Authenticated>());

    when(() => storageService.readAccessToken())
        .thenAnswer((_) async => 'access-token');
    when(() => remoteDataSource.validateToken())
        .thenAnswer((_) async {});

    bloc.add(const AuthCheckRequested());
    await Future.delayed(Duration.zero);

    expect(states.last, isA<Authenticated>());

    when(() => storageService.readRefreshToken())
        .thenAnswer((_) async => 'refresh-token');
    when(() => remoteDataSource.logout('refresh-token'))
        .thenAnswer((_) async {});
    when(() => storageService.clearSession()).thenAnswer((_) async {});

    bloc.add(const AuthLogoutRequested());
    await Future.delayed(Duration.zero);

    expect(states.last, isA<Unauthenticated>());

    await bloc.close();
  });
}
