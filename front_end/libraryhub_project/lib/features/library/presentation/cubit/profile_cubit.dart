import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:libraryhub/core/network/api_error.dart';
import 'package:libraryhub/features/library/data/models/library_models.dart';
import 'package:libraryhub/features/library/domain/library_repository.dart';

class ProfileState {
  final UserProfile? profile;
  final ProfileVerification? verification;
  final bool loading;
  final String? error;

  const ProfileState({
    this.profile,
    this.verification,
    this.loading = false,
    this.error,
  });
}

class ProfileCubit extends Cubit<ProfileState> {
  final LibraryRepository repository;

  ProfileCubit(this.repository) : super(const ProfileState());

  Future<void> load() async {
    emit(
      ProfileState(
        profile: state.profile,
        loading: true,
        verification: state.verification,
      ),
    );
    try {
      emit(ProfileState(profile: await repository.getProfile()));
    } on ApiFailure catch (failure) {
      emit(ProfileState(profile: state.profile, error: failure.message));
    }
  }

  Future<ProfileVerification?> updateEmail(String email) async {
    final previousProfile = state.profile;
    emit(
      ProfileState(
        profile: state.profile,
        loading: true,
        verification: state.verification,
      ),
    );
    try {
      final result = await repository.updateEmail(email);
      final updatedProfile = result.profile.copyWith(
        name: result.profile.name.isEmpty ? previousProfile?.name : null,
        phone: result.profile.phone.isEmpty ? previousProfile?.phone : null,
        email: result.profile.email ?? previousProfile?.email,
        image: result.profile.image ?? previousProfile?.image,
      );
      emit(
        ProfileState(
          profile: updatedProfile,
          verification: result.verification,
        ),
      );
      return result.verification;
    } on ApiFailure catch (failure) {
      emit(ProfileState(profile: state.profile, error: failure.message));
      return null;
    }
  }
}
