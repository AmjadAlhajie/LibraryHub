import 'dart:async';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:libraryhub/core/network/api_error.dart';
import 'package:libraryhub/features/auth/domain/auth_repository.dart';

abstract class OtpState {}

class OtpInitial extends OtpState {}

class OtpLoading extends OtpState {}

class OtpSent extends OtpState {
  final int resendSeconds;
  final String? message;
  OtpSent({required this.resendSeconds, this.message});
}

class OtpVerified extends OtpState {
  final String message;
  OtpVerified(this.message);
}

class OtpFailure extends OtpState {
  final ApiFailure failure;
  OtpFailure(this.failure);
}

class OtpCubit extends Cubit<OtpState> {
  final AuthRepository repository;
  Timer? _timer;
  int _resendSeconds = 0;

  OtpCubit(this.repository) : super(OtpInitial());

  void start({
    required int resendSeconds,
    required String email,
  }) {
    _resendSeconds = resendSeconds;
    emit(OtpSent(resendSeconds: resendSeconds, message: null));
    _startTimer();
  }

  void startDeliveryFailure({
    required String email,
  }) {
    _resendSeconds = 0;
    emit(OtpSent(
      resendSeconds: 0,
      message: 'auth.otp_delivery_failed',
    ));
  }

  void _startTimer() {
    _timer?.cancel();
    _timer = Timer.periodic(const Duration(seconds: 1), (_) {
      if (_resendSeconds <= 0) {
        _timer?.cancel();
        emit(OtpSent(resendSeconds: 0));
        return;
      }
      _resendSeconds -= 1;
      emit(OtpSent(resendSeconds: _resendSeconds));
    });
  }

  Future<void> verify({
    required String email,
    required String otp,
  }) async {
    emit(OtpLoading());
    try {
      final response = await repository.verifyEmailOtp(
        email: email,
        otp: otp,
      );
      emit(OtpVerified(response.message));
    } on ApiFailure catch (failure) {
      emit(OtpFailure(failure));
      if (failure.status == 'otp_expired' ||
          failure.status == 'too_many_attempts') {
        _timer?.cancel();
      }
    }
  }

  Future<void> resend({required String email}) async {
    if (_resendSeconds > 0) return;
    emit(OtpLoading());
    try {
      final response = await repository.resendEmailOtp(email: email);
      _resendSeconds =
          response.resendAvailableInSeconds ?? 60;
      emit(OtpSent(
        resendSeconds: _resendSeconds,
        message: response.message,
      ));
      _startTimer();
    } on ApiFailure catch (failure) {
      emit(OtpFailure(failure));
    }
  }

  @override
  Future<void> close() {
    _timer?.cancel();
    return super.close();
  }
}
