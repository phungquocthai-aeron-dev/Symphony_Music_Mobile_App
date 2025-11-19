import 'package:flutter/material.dart';
import 'package:symphony_music_app/core/constants.dart';

class ThemeProvider with ChangeNotifier {
  Color _primaryColor = AppColors.blueColor;
  bool _isDarkMode = true;

  bool get isDarkMode => _isDarkMode;

  Color get primaryColor => _primaryColor;

  Color get textPrimary =>
      _isDarkMode ? AppColors.whiteColor : AppColors.blackColor;

  Color get darkGreyColor =>
      _isDarkMode ? AppColors.darkGreyColor : AppColors.lightGreyColor;

  Color get blackColor =>
      _isDarkMode ? AppColors.blackColor : AppColors.whiteColor;

  Color get whiteColor =>
      _isDarkMode ? AppColors.whiteColor : AppColors.blackColor;

  Color get lightGreyColor =>
      _isDarkMode ? AppColors.greyColor : AppColors.lightGreyColor;

  final List<Color> availableColors = [
    AppColors.orangePastelColor,
    AppColors.yellowColor,
    AppColors.greenColor,
    AppColors.blueColor,
    AppColors.purpleColor,
    AppColors.pinkStrongColor,
    AppColors.sandColor,
    AppColors.greenNeonColor,
    AppColors.redColor,
    AppColors.blueNeonColor,
    AppColors.pinkColor,
    AppColors.orangeColor,
  ];

  void setPrimaryColor(Color color) {
    _primaryColor = color;
    notifyListeners();
  }

  void toggleDarkMode() {
    _isDarkMode = !_isDarkMode;
    notifyListeners();
  }

  LinearGradient get backgroundGradient {
    return LinearGradient(
      colors: [primaryColor, _isDarkMode ? Colors.black : Colors.white],
      begin: Alignment.topCenter,
      end: Alignment.bottomCenter,
    );
  }
}
