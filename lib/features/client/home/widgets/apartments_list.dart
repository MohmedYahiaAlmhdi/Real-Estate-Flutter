import 'package:flutter/material.dart';
import 'package:flutter_animate/flutter_animate.dart';
import 'package:get/get.dart';

import '../controllers/home_controller.dart';
import 'apartment_card.dart';

class ApartmentsList extends StatelessWidget {
  const ApartmentsList({super.key});

  @override
  Widget build(BuildContext context) {
    final HomeController controller = Get.find();

    return Obx(() {
      if (controller.filteredApartments.isEmpty) {
        return Center(
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Icon(Icons.search_off, size: 60, color: Colors.grey[300]),
              const SizedBox(height: 10),
              Text("no_results".tr, style: TextStyle(color: Colors.grey)),
            ],
          ),
        ).animate().fadeIn();
      }

      return ListView.builder(
        padding: const EdgeInsets.symmetric(horizontal: 20),
        itemCount: controller.filteredApartments.length,
        itemBuilder: (context, index) {
          final apartment = controller.filteredApartments[index];
          return Padding(
            padding: const EdgeInsets.only(bottom: 20),
            child: ApartmentCard(apartment: apartment)
                .animate()
                .fadeIn(delay: (index * 100).ms)
                .slideY(begin: 0.1, end: 0),
          );
        },
      );
    });
  }
}
