import 'package:flutter/material.dart';
import 'package:get/get.dart';

import '../../../../core/constants/app_colors.dart';
import '../../../../core/constants/syria_locations.dart';
import '../../../../shared/widgets/premium_button.dart';
import '../../home/controllers/home_controller.dart';

class FilterBottomSheet extends StatelessWidget {
  const FilterBottomSheet({super.key});

  @override
  Widget build(BuildContext context) {
    final HomeController controller = Get.find<HomeController>();

    return Container(
      height: MediaQuery.of(context).size.height * 0.85,
      padding: const EdgeInsets.all(24),
      decoration: BoxDecoration(
        color: context.theme.cardColor,
        borderRadius: const BorderRadius.vertical(top: Radius.circular(30)),
      ),
      child: Column(
        children: [
          Container(
            width: 50,
            height: 5,
            decoration: BoxDecoration(
              color: Colors.grey[300],
              borderRadius: BorderRadius.circular(10),
            ),
          ),
          const SizedBox(height: 20),

          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(
                "filter_title".tr,
                style: const TextStyle(
                  fontSize: 22,
                  fontWeight: FontWeight.bold,
                ),
              ),
              TextButton(
                onPressed: controller.resetFilters,
                child: Text(
                  "reset".tr,
                  style: const TextStyle(color: Colors.red),
                ),
              ),
            ],
          ),
          const Divider(),

          Expanded(
            child: SingleChildScrollView(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    "location_label".tr,
                    style: const TextStyle(
                      fontWeight: FontWeight.bold,
                      fontSize: 16,
                    ),
                  ),
                  const SizedBox(height: 10),

                  Obx(
                    () => _buildDropdown(
                      value: controller.currentGovernorate.value,
                      items: SyriaLocations.governorates,
                      hint: "governorate".tr,
                      onChanged: (val) => controller.updateCityList(val!),
                      context: context,
                    ),
                  ),

                  const SizedBox(height: 10),

                  Obx(() {
                    if (controller.currentGovernorate.value == 'الكل') {
                      return const SizedBox.shrink();
                    }

                    var cities = [
                      'all'.tr,
                      ...SyriaLocations.getCities(
                        controller.currentGovernorate.value,
                      ),
                    ];

                    if (!cities.contains(controller.currentCity.value)) {
                      WidgetsBinding.instance.addPostFrameCallback((_) {
                        controller.currentCity.value = 'الكل';
                      });
                    }

                    return _buildDropdown(
                      value: cities.contains(controller.currentCity.value)
                          ? controller.currentCity.value
                          : 'all'.tr,
                      items: cities,
                      hint: "city_area".tr,
                      onChanged: (val) => controller.currentCity.value = val!,
                      context: context,
                    );
                  }),

                  const SizedBox(height: 25),

                  Obx(
                    () => Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        Text(
                          "price_range".tr,
                          style: const TextStyle(
                            fontWeight: FontWeight.bold,
                            fontSize: 16,
                          ),
                        ),
                        Text(
                          "${controller.currentPriceRange.value.start.toInt()} - ${controller.currentPriceRange.value.end.toInt()}",
                          style: const TextStyle(
                            color: AppColors.primary,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                      ],
                    ),
                  ),
                  Obx(
                    () => RangeSlider(
                      values: controller.currentPriceRange.value,
                      min: 0,
                      max: 100000000,
                      divisions: 100,
                      activeColor: AppColors.primary,
                      inactiveColor: Colors.grey[300],
                      onChanged: (v) => controller.currentPriceRange.value = v,
                    ),
                  ),

                  const SizedBox(height: 25),

                  Text(
                    "rooms_count".tr,
                    style: const TextStyle(
                      fontWeight: FontWeight.bold,
                      fontSize: 16,
                    ),
                  ),
                  const SizedBox(height: 10),
                  Obx(
                    () => Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [1, 2, 3, 4, 5].map((e) {
                        final isSelected = controller.currentRooms.value == e;
                        return GestureDetector(
                          onTap: () => controller.currentRooms.value = e,
                          child: AnimatedContainer(
                            duration: const Duration(milliseconds: 200),
                            width: 50,
                            height: 50,
                            decoration: BoxDecoration(
                              color: isSelected
                                  ? AppColors.primary
                                  : Colors.transparent,
                              border: Border.all(
                                color: isSelected
                                    ? AppColors.primary
                                    : Colors.grey[300]!,
                              ),
                              borderRadius: BorderRadius.circular(12),
                            ),
                            child: Center(
                              child: Text(
                                "$e",
                                style: TextStyle(
                                  color: isSelected
                                      ? Colors.white
                                      : Colors.grey,
                                  fontWeight: FontWeight.bold,
                                  fontSize: 16,
                                ),
                              ),
                            ),
                          ),
                        );
                      }).toList(),
                    ),
                  ),

                  const SizedBox(height: 25),

                  Text(
                    "facilities_services".tr,
                    style: const TextStyle(
                      fontWeight: FontWeight.bold,
                      fontSize: 16,
                    ),
                  ),
                  const SizedBox(height: 10),
                  Obx(
                    () => Wrap(
                      spacing: 8,
                      runSpacing: 8,
                      children: controller.allFacilities.map((facilityKey) {
                        final isSelected = controller.selectedFacilities
                            .contains(facilityKey);
                        return FilterChip(
                          label: Text(facilityKey.tr),
                          selected: isSelected,
                          selectedColor: AppColors.secondary.withValues(
                            alpha: 0.2,
                          ),
                          checkmarkColor: AppColors.secondary,
                          labelStyle: TextStyle(
                            color: isSelected
                                ? AppColors.secondary
                                : Colors.grey[600],
                            fontWeight: isSelected
                                ? FontWeight.bold
                                : FontWeight.normal,
                          ),
                          backgroundColor:
                              context.theme.scaffoldBackgroundColor,
                          onSelected: (bool selected) {
                            if (selected) {
                              controller.selectedFacilities.add(facilityKey);
                            } else {
                              controller.selectedFacilities.remove(facilityKey);
                            }
                          },
                        );
                      }).toList(),
                    ),
                  ),

                  const SizedBox(height: 20),
                ],
              ),
            ),
          ),

          const SizedBox(height: 10),

          PremiumButton(
            text: "show_results".tr,
            onPressed: controller.applyFilters,
          ),
        ],
      ),
    );
  }

  Widget _buildDropdown({
    required String value,
    required List<String> items,
    required String hint,
    required Function(String?) onChanged,
    required BuildContext context,
  }) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 15),
      decoration: BoxDecoration(
        color: context.theme.scaffoldBackgroundColor,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: Colors.grey.withValues(alpha: 0.2)),
      ),
      child: DropdownButtonHideUnderline(
        child: DropdownButton<String>(
          value: items.contains(value) ? value : null,
          hint: Text(hint),
          isExpanded: true,
          icon: const Icon(Icons.arrow_drop_down, color: AppColors.primary),
          items: items.map((String val) {
            return DropdownMenuItem<String>(value: val, child: Text(val));
          }).toList(),
          onChanged: onChanged,
        ),
      ),
    );
  }
}
