import 'package:movies_app/core/errors/failures.dart';

abstract class OnboardingRepository {
  bool isOnboardingCompleted();
  Future<Result<void>> completeOnboarding();
}
