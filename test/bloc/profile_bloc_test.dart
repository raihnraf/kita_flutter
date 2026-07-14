import 'package:bloc_test/bloc_test.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:kita_flutter/features/profile/domain/models/user.dart';
import 'package:kita_flutter/features/profile/domain/repositories/profile_repository.dart';
import 'package:kita_flutter/features/profile/presentation/bloc/profile_bloc.dart';
import 'package:mocktail/mocktail.dart';

class MockProfileRepository extends Mock implements ProfileRepository {}

void main() {
  late MockProfileRepository profileRepository;

  const testUser = User(
    fullName: 'Budi Santoso',
    email: 'budi@mail.com',
    activeLoansCount: 2,
  );

  setUp(() {
    profileRepository = MockProfileRepository();
  });

  group('ProfileBloc', () {
    blocTest<ProfileBloc, ProfileState>(
      'emits [Loading, Ready] on successful fetch',
      setUp: () {
        when(() => profileRepository.getProfile())
            .thenAnswer((_) async => testUser);
      },
      build: () => ProfileBloc(profileRepository: profileRepository),
      act: (bloc) => bloc.add(const ProfileRequested()),
      expect: () => [
        isA<ProfileLoading>(),
        isA<ProfileReady>(),
      ],
      verify: (bloc) {
        final state = bloc.state as ProfileReady;
        expect(state.user.fullName, 'Budi Santoso');
        expect(state.user.email, 'budi@mail.com');
        expect(state.user.activeLoansCount, 2);
      },
    );

    blocTest<ProfileBloc, ProfileState>(
      'emits [Loading, Error] on failed fetch',
      setUp: () {
        when(() => profileRepository.getProfile())
            .thenThrow(Exception('Server error'));
      },
      build: () => ProfileBloc(profileRepository: profileRepository),
      act: (bloc) => bloc.add(const ProfileRequested()),
      expect: () => [
        isA<ProfileLoading>(),
        isA<ProfileError>(),
      ],
    );
  });
}
