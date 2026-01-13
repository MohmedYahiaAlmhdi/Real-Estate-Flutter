import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:get_storage/get_storage.dart';

import '../../../core/constants/app_assets.dart';
import '../../auth/screens/auth_screen.dart';

class OnboardingController extends GetxController {
  var currentPage = 0.obs;
  final pageController = PageController();
  final _box = GetStorage();

  final List<OnboardingModel> pages = [
    OnboardingModel(
      image: AppAssets.onBoarding1,
      title: "اكتشف منزل أحلامك",
      desc: "تصفح آلاف الشقق الفاخرة والفلل الراقية.",
    ),
    OnboardingModel(
      image: AppAssets.onBoarding2,
      title: "حجز فوري وآمن",
      desc: "نظام حجز متطور يضمن لك تجربة سلسة.",
    ),
    OnboardingModel(
      image: AppAssets.onBoarding3,
      title: "رفاهية بلا حدود",
      desc: "استمتع بإقامة استثنائية مع خدمات متكاملة.",
    ),
  ];

  void onPageChanged(int index) => currentPage.value = index;

  void nextPage() {
    if (currentPage.value == pages.length - 1) {
      finishOnboarding();
    } else {
      pageController.nextPage(
        duration: const Duration(milliseconds: 500),
        curve: Curves.easeInOut,
      );
    }
  }

  void finishOnboarding() {
    _box.write('seenOnboarding', true);
    Get.offAll(() => const AuthScreen());
  }
}

class OnboardingModel {
  final String image, title, desc;
  OnboardingModel({
    required this.image,
    required this.title,
    required this.desc,
  });
}
