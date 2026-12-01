import 'package:equatable/equatable.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:injectable/injectable.dart';
import 'package:movies_app/core/errors/failures.dart';
import 'package:movies_app/features/onboarding/domain/use_cases/onboarding_use_cases.dart';

enum OnboardingStatus { initial, completed, error }

class OnboardingState extends Equatable {
  final int currentIndex;
  final OnboardingStatus status;
  final String? errorMessage;

  const OnboardingState({
    this.currentIndex = 0,
    this.status = OnboardingStatus.initial,
    this.errorMessage,
  });

  OnboardingState copyWith({
    int? currentIndex,
    OnboardingStatus? status,
    String? errorMessage,
  }) {
    return OnboardingState(
      currentIndex: currentIndex ?? this.currentIndex,
      status: status ?? this.status,
      errorMessage: errorMessage,
    );
  }

  @override
  List<Object?> get props => [currentIndex, status, errorMessage];
}

@injectable
class OnboardingCubit extends Cubit<OnboardingState> {
  final CompleteOnboardingUseCase _completeOnboardingUseCase;

  OnboardingCubit(this._completeOnboardingUseCase)
      : super(const OnboardingState());

  void onPageChanged(int index) {
    emit(state.copyWith(currentIndex: index));
  }

  Future<void> completeOnboarding() async {
    final result = await _completeOnboardingUseCase();
    switch (result) {
      case Success():
        emit(state.copyWith(status: OnboardingStatus.completed));
      case ErrorResult(:final failure):
        emit(state.copyWith(
          status: OnboardingStatus.error,
          errorMessage: failure.message,
        ));
    }
  }
}
