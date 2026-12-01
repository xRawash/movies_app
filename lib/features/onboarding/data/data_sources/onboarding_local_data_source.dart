import 'package:injectable/injectable.dart';
import 'package:shared_preferences/shared_preferences.dart';

abstract class OnboardingLocalDataSource {
  bool isOnboardingCompleted();
  Future<void> setOnboardingCompleted();
}

@LazySingleton(as: OnboardingLocalDataSource)
class OnboardingLocalDataSourceImpl implements OnboardingLocalDataSource {
  static const String _key = 'finishedOnboarding';
  final SharedPreferences _prefs;

  OnboardingLocalDataSourceImpl(this._prefs);

  @override
  bool isOnboardingCompleted() => _prefs.getBool(_key) ?? false;

  @override
  Future<void> setOnboardingCompleted() async {
    await _prefs.setBool(_key, true);
  }
}
