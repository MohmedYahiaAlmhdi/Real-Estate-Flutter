import 'package:flutter/material.dart';
import 'package:get/get.dart';

import '../controllers/home_controller.dart';
import 'category_chip.dart';

class CategoriesList extends StatelessWidget {
  const CategoriesList({super.key});

  @override
  Widget build(BuildContext context) {
    final HomeController controller = Get.find();

    return SizedBox(
      height: 45,
      child: ListView.builder(
        scrollDirection: Axis.horizontal,
        padding: const EdgeInsets.symmetric(horizontal: 20),
        itemCount: controller.categories.length,
        itemBuilder: (context, index) {
          return Obx(
            () => CategoryChip(
              label: controller.categories[index].tr,
              isSelected: controller.selectedCategoryIndex.value == index,
              onTap: () => controller.changeCategory(index),
            ),
          );
        },
      ),
    );
  }
}
