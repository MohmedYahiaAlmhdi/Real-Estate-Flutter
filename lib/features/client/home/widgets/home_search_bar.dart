import 'package:flutter/material.dart';
import 'package:get/get.dart';

import '../../../../core/constants/app_colors.dart';
import '../../../../shared/widgets/neu_card.dart';
import '../../filters/screens/filter_bottom_sheet.dart';
import '../controllers/home_controller.dart';

class HomeSearchBar extends StatelessWidget {
  const HomeSearchBar({super.key});

  @override
  Widget build(BuildContext context) {
    final HomeController controller = Get.find();

    return NeuCard(
      borderRadius: 15,
      padding: const EdgeInsets.symmetric(horizontal: 15),
      child: TextField(
        controller: controller.searchController,
        onChanged: (value) {
        },
        decoration: InputDecoration(
          hintText: 'Search'.tr,
          border: InputBorder.none,
          icon: const Icon(Icons.search, color: AppColors.primary),

          suffixIcon: GestureDetector(
            onTap: () {
              Get.bottomSheet(
                const FilterBottomSheet(),
                isScrollControlled:
                    true,
                backgroundColor: Colors.transparent,
                enterBottomSheetDuration: const Duration(milliseconds: 300),
              );
            },
            child: Container(
              margin: const EdgeInsets.all(8),
              padding: const EdgeInsets.all(5),
              decoration: BoxDecoration(
                color: AppColors.secondary.withValues(alpha: 0.2),
                borderRadius: BorderRadius.circular(8),
              ),
              child: const Icon(
                Icons.tune,
                color: AppColors.secondary,
                size: 20,
              ),
            ),
          ),
        ),
      ),
    );
  }
}
