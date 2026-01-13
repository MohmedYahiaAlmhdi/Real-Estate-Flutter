import 'package:flutter/material.dart';
import 'package:get/get.dart';

import '../../../../core/constants/app_colors.dart';
import '../../../../data/models/apartment_model.dart';
import '../controllers/admin_controller.dart';

class PropertiesManagementScreen extends StatelessWidget {
  const PropertiesManagementScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final AdminController controller = Get.find();

    return DefaultTabController(
      length: 2,
      child: Scaffold(
        backgroundColor: context.theme.scaffoldBackgroundColor,
        appBar: AppBar(
          title: const Text(
            "إدارة الشقق",
            style: TextStyle(fontWeight: FontWeight.bold),
          ),
          backgroundColor: context.theme.scaffoldBackgroundColor,
          elevation: 0,
          toolbarHeight: 0,
          bottom: TabBar(
            labelColor: AppColors.primary,
            unselectedLabelColor: Colors.grey,
            indicatorColor: AppColors.primary,
            tabs: const [
              Tab(text: "بانتظار الموافقة ⚠️"),
              Tab(text: "جميع الشقق"),
            ],
          ),
        ),
        body: Column(
          children: [
            Align(
              alignment: Alignment.centerLeft,
              child: IconButton(
                onPressed: () {
                  controller.fetchAllApartments();
                  controller.fetchPendingApartments();
                },
                icon: const Icon(Icons.refresh),
              ),
            ),
            Expanded(
              child: TabBarView(
                children: [
                  _buildGrid(
                    controller.pendingApartments,
                    controller,
                    isPending: true,
                  ),

                  _buildGrid(
                    controller.allApartments,
                    controller,
                    isPending: false,
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildGrid(
    RxList<ApartmentModel> list,
    AdminController controller, {
    required bool isPending,
  }) {
    return Obx(() {
      if (list.isEmpty) {
        return Center(
          child: Text(
            isPending ? "لا توجد شقق بانتظار الموافقة" : "لا توجد شقق",
          ),
        );
      }
      return GridView.builder(
        padding: const EdgeInsets.all(16),
        gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
          crossAxisCount: Get.width > 900 ? 3 : (Get.width > 600 ? 2 : 1),
          crossAxisSpacing: 16,
          mainAxisSpacing: 16,
          childAspectRatio: isPending ? 0.70 : 0.82,
        ),
        itemCount: list.length,
        itemBuilder: (context, index) {
          return _AdminPropertyCard(
            apt: list[index],
            isPending: isPending,
            controller: controller,
          );
        },
      );
    });
  }
}

class _AdminPropertyCard extends StatelessWidget {
  final ApartmentModel apt;
  final bool isPending;
  final AdminController controller;

  const _AdminPropertyCard({
    required this.apt,
    required this.isPending,
    required this.controller,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: BoxDecoration(
        color: context.theme.cardColor,
        borderRadius: BorderRadius.circular(15),
        boxShadow: [BoxShadow(color: Colors.black12, blurRadius: 10)],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Expanded(
            flex: 3,
            child: ClipRRect(
              borderRadius: const BorderRadius.vertical(
                top: Radius.circular(15),
              ),
              child: Image.network(
                apt.mainImage.isNotEmpty
                    ? apt.mainImage
                    : "https://via.placeholder.com/300",
                width: double.infinity,
                fit: BoxFit.cover,
                errorBuilder: (_, _, _) => Container(
                  color: Colors.grey[200],
                  child: const Icon(Icons.broken_image),
                ),
              ),
            ),
          ),
          Expanded(
            flex: isPending ? 3 : 2,
            child: Padding(
              padding: const EdgeInsets.all(12.0),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    apt.title,
                    style: const TextStyle(fontWeight: FontWeight.bold),
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                  ),
                  Text(
                    "${apt.price.toInt()} ل.س",
                    style: const TextStyle(
                      color: AppColors.primary,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                  const SizedBox(height: 5),
                  Text(
                    "المالك: ${apt.hostName}",
                    style: const TextStyle(color: Colors.grey, fontSize: 12),
                  ),

                  const Spacer(),

                  if (isPending)
                    Row(
                      children: [
                        Expanded(
                          child: ElevatedButton(
                            style: ElevatedButton.styleFrom(
                              backgroundColor: Colors.green,
                              padding: EdgeInsets.zero,
                              minimumSize: const Size(0, 35),
                            ),
                            onPressed: () =>
                                controller.approveApartment(apt.id),
                            child: const Text(
                              "قبول",
                              style: TextStyle(
                                color: Colors.white,
                                fontSize: 14,
                              ),
                            ),
                          ),
                        ),
                        const SizedBox(width: 8),
                        Expanded(
                          child: OutlinedButton(
                            style: OutlinedButton.styleFrom(
                              foregroundColor: Colors.red,
                              padding: EdgeInsets.zero,
                              minimumSize: const Size(0, 35),
                            ),
                            onPressed: () => controller.rejectApartment(apt.id),
                            child: const Text(
                              "رفض",
                              style: TextStyle(fontSize: 14),
                            ),
                          ),
                        ),
                      ],
                    )
                  else
                    Align(
                      alignment: Alignment.centerLeft,
                      child: InkWell(
                        onTap: () => controller.rejectApartment(apt.id),
                        child: const Icon(
                          Icons.delete_outline,
                          color: Colors.red,
                        ),
                      ),
                    ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}
