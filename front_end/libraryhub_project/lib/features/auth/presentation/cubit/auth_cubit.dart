import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:libraryhub/core/network/api_error.dart';
import 'package:libraryhub/features/auth/data/models/auth_models.dart';
import 'package:libraryhub/features/auth/domain/auth_repository.dart';

abstract class AuthState {}

class AuthInitial extends AuthState {}

class AuthLoading extends AuthState {}

class Authenticated extends AuthState {
  final CurrentUser user;
  Authenticated(this.user);
}

class Unauthenticated extends AuthState {
  final String? message;
  final ApiFailure? failure;
  Unauthenticated({this.message, this.failure});
}

class RegistrationPending extends AuthState {
  final RegisterResponse response;
  RegistrationPending(this.response);
}

class AuthCubit extends Cubit<AuthState> {
  final AuthRepository repository;

  AuthCubit(this.repository) : super(AuthInitial());

  Future<void> restoreSession() async {
    emit(AuthLoading());
    final token = await repository.readToken();
    if (token == null || token.isEmpty) {
      emit(Unauthenticated());
      return;
    }

    try {
      final user = await repository.getCurrentUser();
      emit(Authenticated(user));
    } on ApiFailure catch (failure) {
      await repository.deleteToken();
      emit(Unauthenticated(failure: failure));
    }
  }

  Future<void> register({
    required String name,
    required String phone,
    required String email,
    required String password,
    required String passwordConfirmation,
  }) async {
    emit(AuthLoading());
    try {
      final response = await repository.register(
        name: name,
        phone: phone,
        email: email,
        password: password,
        passwordConfirmation: passwordConfirmation,
      );
      emit(RegistrationPending(response));
    } on ApiFailure catch (failure) {
      emit(Unauthenticated(failure: failure));
    }
  }

  Future<void> login({
    required String phone,
    required String password,
  }) async {
    emit(AuthLoading());
    try {
      final loginResponse = await repository.login(
        phone: phone,
        password: password,
      );
      await repository.saveToken(loginResponse.token);
      final user = await repository.getCurrentUser();
      emit(Authenticated(user));
    } on ApiFailure catch (failure) {
      emit(Unauthenticated(failure: failure));
    }
  }

  Future<void> logout() async {
    emit(AuthLoading());
    try {
      await repository.logout();
    } on ApiFailure {
      // Securely clear the local session even if the server request fails.
    }
    await repository.deleteToken();
    emit(Unauthenticated());
  }
}
