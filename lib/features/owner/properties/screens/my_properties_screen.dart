import 'package:flutter/material.dart';
import 'package:get/get.dart';

import '../../../../core/constants/app_colors.dart';
import '../../../../shared/widgets/premium_card.dart';
import '../controllers/my_properties_controller.dart';
import 'add_property_screen.dart';

class MyPropertiesScreen extends StatelessWidget {
  const MyPropertiesScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final MyPropertiesController controller = Get.put(MyPropertiesController());

    WidgetsBinding.instance.addPostFrameCallback((_) {
      controller.fetchMyProperties();
    });

    return Scaffold(
      appBar: AppBar(
        title: Text("my_properties_title".tr),
        actions: [
          IconButton(
            icon: const Icon(Icons.add),
            onPressed: () {
              Get.to(() => const AddPropertyScreen());
            },
          ),
        ],
      ),
      body: Obx(() {
        if (controller.isLoading.value) {
          return const Center(child: CircularProgressIndicator());
        }

        return RefreshIndicator(
          onRefresh: () async {
            await controller.fetchMyProperties();
          },
          child: controller.myProperties.isEmpty
              ? ListView(
                  children: [
                    const SizedBox(height: 300),
                    Center(
                      child: Text("no_properties_added".tr),
                    ),
                  ],
                )
              : ListView.builder(
                  padding: const EdgeInsets.all(20),
                  itemCount: controller.myProperties.length,
                  itemBuilder: (context, index) {
                    final property = controller.myProperties[index];
                    return Padding(
                      padding: const EdgeInsets.only(bottom: 20),
                      child: PremiumCard(
                        child: ListTile(
                          contentPadding: const EdgeInsets.all(10),
                          leading: ClipRRect(
                            borderRadius: BorderRadius.circular(8),
                            child: Image.network(
                              property.mainImage,
                              width: 60,
                              height: 60,
                              fit: BoxFit.cover,
                              errorBuilder: (c, e, s) => Container(
                                color: Colors.grey[300],
                                width: 60,
                                height: 60,
                                child: const Icon(Icons.home),
                              ),
                            ),
                          ),
                          title: Text(
                            property.title,
                            style: const TextStyle(fontWeight: FontWeight.bold),
                          ),
                          subtitle: Text(
                            "${property.price.toInt()} ${"currency".tr} / ${"night_str".tr}",
                          ),
                          trailing: PopupMenuButton(
                            itemBuilder: (context) => [
                              PopupMenuItem(
                                value: 'edit',
                                child: Text("edit".tr),
                              ),
                              PopupMenuItem(
                                value: 'delete',
                                child: Text(
                                  "delete".tr,
                                  style: const TextStyle(color: Colors.red),
                                ),
                              ),
                            ],
                            onSelected: (val) {
                              if (val == 'delete') {
                                controller.deleteProperty(property.id);
                              } else if (val == 'edit') {
                              }
                            },
                          ),
                        ),
                      ),
                    );
                  },
                ),
        );
      }),
      floatingActionButton: FloatingActionButton(
        onPressed: () => Get.to(() => const AddPropertyScreen()),
        backgroundColor: AppColors.primary,
        child: const Icon(Icons.add, color: Colors.white),
      ),
    );
  }
}
