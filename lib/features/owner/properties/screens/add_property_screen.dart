import 'dart:io';

import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:uni_pro_real_estate/features/client/apartment/controllers/apartment_controller.dart';

import '../../../../core/constants/app_colors.dart';
import '../../../../core/constants/syria_locations.dart';
import '../../../../shared/widgets/neu_input.dart';
import '../../../../shared/widgets/premium_button.dart';

class AddPropertyScreen extends StatelessWidget {
  const AddPropertyScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final controller = Get.put(ApartmentController());

    return Scaffold(
      appBar: AppBar(title: Text("add_property_title".tr)),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(20),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              "images_label".tr,
              style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 16),
            ),
            const SizedBox(height: 10),
            Obx(
              () => SizedBox(
                height: 120,
                child: ListView(
                  scrollDirection: Axis.horizontal,
                  children: [
                    GestureDetector(
                      onTap: controller.pickImages,
                      child: Container(
                        width: 100,
                        decoration: BoxDecoration(
                          color: Colors.grey[200],
                          borderRadius: BorderRadius.circular(15),
                          border: Border.all(color: Colors.grey),
                        ),
                        child: Column(
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: [
                            const Icon(Icons.add_a_photo, color: Colors.grey),
                            const SizedBox(height: 5),
                            Text(
                              "add_photo".tr,
                              style: const TextStyle(color: Colors.grey),
                            ),
                          ],
                        ),
                      ),
                    ),
                    const SizedBox(width: 10),

                    ...controller.selectedImages.map((xfile) {
                      return Padding(
                        padding: const EdgeInsets.only(right: 10),
                        child: ClipRRect(
                          borderRadius: BorderRadius.circular(15),
                          child: Stack(
                            children: [
                              kIsWeb
                                  ? Image.network(
                                      xfile.path,
                                      width: 100,
                                      height: 120,
                                      fit: BoxFit.cover,
                                      errorBuilder: (c, e, s) => _errorWidget(),
                                    )
                                  : Image.file(
                                      File(xfile.path),
                                      width: 100,
                                      height: 120,
                                      fit: BoxFit.cover,
                                      errorBuilder: (c, e, s) => _errorWidget(),
                                    ),
                              Positioned(
                                top: 5,
                                right: 5,
                                child: GestureDetector(
                                  onTap: () =>
                                      controller.selectedImages.remove(xfile),
                                  child: Container(
                                    padding: const EdgeInsets.all(4),
                                    decoration: const BoxDecoration(
                                      color: Colors.red,
                                      shape: BoxShape.circle,
                                    ),
                                    child: const Icon(
                                      Icons.close,
                                      size: 12,
                                      color: Colors.white,
                                    ),
                                  ),
                                ),
                              ),
                            ],
                          ),
                        ),
                      );
                    }),
                  ],
                ),
              ),
            ),

            const SizedBox(height: 30),

            NeuInput(
              hint: "property_title_hint".tr,
              icon: Icons.title,
              controller: controller.titleController,
            ),
            const SizedBox(height: 20),

            Text(
              "property_type".tr,
              style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 16),
            ),
            const SizedBox(height: 10),
            _buildDropdownContainer(
              child: Obx(
                () => DropdownButtonHideUnderline(
                  child: DropdownButton<String>(
                    isExpanded: true,
                    value: controller.selectedType.value,
                    icon: const Icon(
                      Icons.arrow_drop_down,
                      color: AppColors.primary,
                    ),
                    items: controller.propertyTypes.map((String type) {
                      return DropdownMenuItem(
                        value: type,
                        child: Text(type.tr),
                      );
                    }).toList(),
                    onChanged: (val) {
                      if (val != null) controller.selectedType.value = val;
                    },
                  ),
                ),
              ),
            ),
            const SizedBox(height: 20),

            Text(
              "location_label".tr,
              style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 16),
            ),
            const SizedBox(height: 10),

            _buildDropdownContainer(
              child: Obx(
                () => DropdownButtonHideUnderline(
                  child: DropdownButton<String>(
                    isExpanded: true,
                    value: controller.selectedGovernorate.value,
                    icon: const Icon(
                      Icons.arrow_drop_down,
                      color: AppColors.primary,
                    ),
                    items: SyriaLocations.governorates.map((String gov) {
                      return DropdownMenuItem(value: gov, child: Text(gov));
                    }).toList(),
                    onChanged: (val) {
                      if (val != null) controller.updateGovernorate(val);
                    },
                  ),
                ),
              ),
            ),
            const SizedBox(height: 10),

            _buildDropdownContainer(
              child: Obx(() {
                var cities = SyriaLocations.getCities(
                  controller.selectedGovernorate.value,
                );

                String? currentCity = controller.selectedCity.value;
                if (!cities.contains(currentCity) && cities.isNotEmpty) {
                  currentCity = cities.first;
                  WidgetsBinding.instance.addPostFrameCallback((_) {
                    controller.selectedCity.value = cities.first;
                  });
                } else if (cities.isEmpty) {
                  currentCity = null;
                }

                return DropdownButtonHideUnderline(
                  child: DropdownButton<String>(
                    isExpanded: true,
                    value: currentCity,
                    hint: Text("city_hint".tr),
                    icon: const Icon(
                      Icons.arrow_drop_down,
                      color: AppColors.primary,
                    ),
                    items: cities.map((String city) {
                      return DropdownMenuItem(value: city, child: Text(city));
                    }).toList(),
                    onChanged: (val) {
                      if (val != null) controller.updateCity(val);
                    },
                  ),
                );
              }),
            ),

            const SizedBox(height: 20),

            Row(
              children: [
                Expanded(
                  flex: 1,
                  child: NeuInput(
                    hint: "price_label".tr,
                    icon: Icons.attach_money,
                    controller: controller.priceController,
                    type: TextInputType.number,
                  ),
                ),
                const SizedBox(width: 15),

                Expanded(
                  flex: 1,
                  child: Container(
                    height: 55,
                    padding: const EdgeInsets.symmetric(horizontal: 5),
                    decoration: BoxDecoration(
                      color: Colors.grey[100],
                      borderRadius: BorderRadius.circular(12),
                      boxShadow: [
                        BoxShadow(
                          color: Colors.grey.shade300,
                          offset: const Offset(4, 4),
                          blurRadius: 10,
                          spreadRadius: 1,
                        ),
                        const BoxShadow(
                          color: Colors.white,
                          offset: Offset(-4, -4),
                          blurRadius: 10,
                          spreadRadius: 1,
                        ),
                      ],
                    ),
                    child: Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        InkWell(
                          onTap: () {
                            if (controller.roomsCount.value > 1) {
                              controller.roomsCount.value--;
                            }
                          },
                          child: const Padding(
                            padding: EdgeInsets.all(8.0),
                            child: Icon(Icons.remove, color: AppColors.primary),
                          ),
                        ),

                        Flexible(
                          child: FittedBox(
                            fit: BoxFit.scaleDown,
                            child: Obx(
                              () => Text(
                                "${controller.roomsCount.value} ${'rooms_label'.tr}",
                                style: const TextStyle(
                                  fontWeight: FontWeight.bold,
                                ),
                              ),
                            ),
                          ),
                        ),

                        InkWell(
                          onTap: () => controller.roomsCount.value++,
                          child: const Padding(
                            padding: EdgeInsets.all(8.0),
                            child: Icon(Icons.add, color: AppColors.primary),
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              ],
            ),

            const SizedBox(height: 20),

            Text(
              "facilities_label".tr,
              style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 16),
            ),
            const SizedBox(height: 10),
            Obx(
              () => Wrap(
                spacing: 8,
                runSpacing: 8,
                children: controller.availableFacilities.map((facility) {
                  final isSelected = controller.selectedFacilities.contains(
                    facility,
                  );
                  return FilterChip(
                    label: Text(facility.tr),
                    selected: isSelected,
                    selectedColor: AppColors.primary.withValues(alpha: 0.2),
                    checkmarkColor: AppColors.primary,
                    labelStyle: TextStyle(
                      color: isSelected ? AppColors.primary : Colors.black,
                      fontWeight: isSelected
                          ? FontWeight.bold
                          : FontWeight.normal,
                    ),
                    onSelected: (_) => controller.toggleFacility(facility),
                  );
                }).toList(),
              ),
            ),

            const SizedBox(height: 20),

            NeuInput(
              hint: "description".tr,
              icon: Icons.description,
              controller: controller.descriptionController,
              maxLines: 4,
            ),

            const SizedBox(height: 40),

            Obx(
              () => PremiumButton(
                text: "submit_property_btn".tr,
                isLoading: controller.isLoading.value,
                onPressed: controller.submitProperty,
              ),
            ),
            const SizedBox(height: 30),
          ],
        ),
      ),
    );
  }

  Widget _buildDropdownContainer({required Widget child}) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 15),
      decoration: BoxDecoration(
        color: Colors.grey[100],
        borderRadius: BorderRadius.circular(12),
        boxShadow: [
          BoxShadow(
            color: Colors.grey.shade300,
            offset: const Offset(4, 4),
            blurRadius: 10,
            spreadRadius: 1,
          ),
          const BoxShadow(
            color: Colors.white,
            offset: Offset(-4, -4),
            blurRadius: 10,
            spreadRadius: 1,
          ),
        ],
      ),
      child: child,
    );
  }

  Widget _errorWidget() {
    return Container(
      width: 100,
      height: 120,
      color: Colors.grey[300],
      child: const Icon(Icons.broken_image),
    );
  }
}
