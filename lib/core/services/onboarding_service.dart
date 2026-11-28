import '../cache/cache_helper.dart';
import '../utils/app_strings.dart';

class OnboardingService {
  final CacheHelper cacheHelper;
  OnboardingService({required this.cacheHelper});

  bool isOnboardingCompleted() {
    return CacheHelper.getBool(key: AppStrings.onboardingSeenKey) ?? false;
  }

  Future<bool> markOnboardingComplete() async {
    return await CacheHelper.saveData(
      key: AppStrings.onboardingSeenKey,
      value: true,
    );
  }
}
