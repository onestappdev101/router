import 'package:flutter/material.dart';
import '../../core/constants/app_colors.dart';

class ThemeController extends ChangeNotifier {
  bool get isDark => AppColors.isDark;

  void toggleTheme() {
    AppColors.isDark = !AppColors.isDark;
    notifyListeners();
  }

  void setTheme(bool dark) {
    if (AppColors.isDark != dark) {
      AppColors.isDark = dark;
      notifyListeners();
    }
  }
}
