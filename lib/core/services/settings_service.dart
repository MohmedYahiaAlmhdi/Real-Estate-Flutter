import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:get_storage/get_storage.dart';

class SettingsService extends GetxService {
  final _box = GetStorage();
  final isDarkMode = false.obs;
  final currentLang = 'ar'.obs;

  Future<SettingsService> init() async {
    await GetStorage.init();
    isDarkMode.value = _box.read('isDarkMode') ?? false;
    currentLang.value = _box.read('lang') ?? 'ar';
    Get.changeThemeMode(isDarkMode.value ? ThemeMode.dark : ThemeMode.light);
    return this;
  }

  void toggleTheme() {
    isDarkMode.value = !isDarkMode.value;
    Get.changeThemeMode(isDarkMode.value ? ThemeMode.dark : ThemeMode.light);
    _box.write('isDarkMode', isDarkMode.value);
  }

  void changeLanguage(String lang) {
    currentLang.value = lang;
    Get.updateLocale(Locale(lang));
    _box.write('lang', lang);
  }
}
