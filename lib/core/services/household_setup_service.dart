import 'package:tadbirrah/core/cache/cache_helper.dart';
import 'package:tadbirrah/core/utils/app_strings.dart';

class HouseholdSetupService {
  HouseholdSetupService();

  Future<void> setHouseholdSetupScreenSeen() async {
    await CacheHelper.saveData(
        key: AppStrings.householdSetupScreenSeenKey, value: 'true');
  }

  Future<bool> isHouseholdSetupScreenSeen() async {
    final value =
        await CacheHelper.getData(key: AppStrings.householdSetupScreenSeenKey);
    return value == 'true';
  }

  Future<void> clearHouseholdSetupScreenSeen() async {
    await CacheHelper.removeData(key: AppStrings.householdSetupScreenSeenKey);
  }
}
