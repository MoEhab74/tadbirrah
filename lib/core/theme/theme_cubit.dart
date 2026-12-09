import 'package:bloc/bloc.dart';
import 'package:flutter/material.dart';
import 'package:tadbirrah/core/cache/cache_helper.dart';
import 'package:tadbirrah/core/utils/app_strings.dart';

class ThemeCubit extends Cubit<ThemeMode> {
  ThemeCubit() : super(_loadSavedTheme());

  static ThemeMode _loadSavedTheme() {
    final saved = CacheHelper.getString(key: AppStrings.themeModeKey);
    if (saved == 'dark') return ThemeMode.dark;
    return ThemeMode.light; 
  }

  Future<void> setTheme(bool isLight) async {
    final nextMode = isLight ? ThemeMode.light : ThemeMode.dark;
    if (state == nextMode) return;
    await CacheHelper.saveData(
      key: AppStrings.themeModeKey,
      value: isLight ? 'light' : 'dark',
    );
    emit(nextMode);
  }
}