import 'package:flutter/foundation.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:libraryhub/core/storage/onboarding_storage.dart';

class OnboardingState {
  final bool completed;
  final bool loading;

  const OnboardingState({required this.completed, required this.loading});
}

class OnboardingCubit extends Cubit<OnboardingState> {
  final OnboardingStorage storage;

  OnboardingCubit(this.storage)
    : super(const OnboardingState(completed: false, loading: true));

  Future<void> restore() async {
    emit(
      OnboardingState(completed: await storage.isCompleted(), loading: false),
    );
  }

  Future<void> complete() async {
    try {
      await storage.setCompleted();
      emit(const OnboardingState(completed: true, loading: false));
    } on Exception catch (error, stackTrace) {
      debugPrint('Unable to persist onboarding completion: $error');
      debugPrintStack(stackTrace: stackTrace);
      emit(const OnboardingState(completed: false, loading: false));
    }
  }
}
