import 'package:injectable/injectable.dart';
import 'package:movies_app/core/errors/failures.dart';
import 'package:movies_app/features/onboarding/data/data_sources/onboarding_local_data_source.dart';
import 'package:movies_app/features/onboarding/domain/repositories/onboarding_repository.dart';

@LazySingleton(as: OnboardingRepository)
class OnboardingRepositoryImpl implements OnboardingRepository {
  final OnboardingLocalDataSource _localDataSource;

  OnboardingRepositoryImpl(this._localDataSource);

  @override
  bool isOnboardingCompleted() => _localDataSource.isOnboardingCompleted();

  @override
  Future<Result<void>> completeOnboarding() async {
    try {
      await _localDataSource.setOnboardingCompleted();
      return const Success(null);
    } catch (e) {
      return ErrorResult(CacheFailure(e.toString()));
    }
  }
}
