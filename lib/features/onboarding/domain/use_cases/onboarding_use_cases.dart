import 'package:injectable/injectable.dart';
import 'package:movies_app/core/errors/failures.dart';
import 'package:movies_app/features/onboarding/domain/repositories/onboarding_repository.dart';

@injectable
class CompleteOnboardingUseCase {
  final OnboardingRepository _repository;

  CompleteOnboardingUseCase(this._repository);

  Future<Result<void>> call() => _repository.completeOnboarding();
}

@injectable
class CheckOnboardingUseCase {
  final OnboardingRepository _repository;

  CheckOnboardingUseCase(this._repository);

  bool call() => _repository.isOnboardingCompleted();
}
