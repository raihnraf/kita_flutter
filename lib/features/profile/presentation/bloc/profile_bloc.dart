import 'dart:async';

import 'package:equatable/equatable.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../../core/error/app_exception.dart';
import '../../domain/models/user.dart';
import '../../domain/repositories/profile_repository.dart';

part 'profile_event.dart';
part 'profile_state.dart';

class ProfileBloc extends Bloc<ProfileEvent, ProfileState> {
  ProfileBloc({required ProfileRepository profileRepository})
      : _profileRepository = profileRepository,
        super(const ProfileInitial()) {
    on<ProfileRequested>(_onRequested);
  }

  final ProfileRepository _profileRepository;

  Future<void> _onRequested(
    ProfileRequested event,
    Emitter<ProfileState> emit,
  ) async {
    emit(const ProfileLoading());
    try {
      final user = await _profileRepository.getProfile();
      emit(ProfileReady(user: user));
    } on AppException catch (e) {
      emit(ProfileError(message: e.message));
    } catch (e) {
      emit(const ProfileError(message: 'Terjadi kesalahan yang tidak diketahui'));
    }
  }
}
