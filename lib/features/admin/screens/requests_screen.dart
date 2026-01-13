import 'package:flutter/material.dart';
import 'package:get/get.dart';

import '../../../../core/constants/app_colors.dart';
import '../../../../data/models/user_model.dart';
import '../controllers/admin_controller.dart';
import '../widgets/request_item_card.dart';

class RequestsScreen extends StatelessWidget {
  const RequestsScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final AdminController controller = Get.find<AdminController>();

    return DefaultTabController(
      length: 2,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Padding(
            padding: EdgeInsets.symmetric(horizontal: 20, vertical: 10),
            child: Text(
              "طلبات الانضمام",
              style: TextStyle(fontSize: 24, fontWeight: FontWeight.bold),
            ),
          ),

          Container(
            height: 45,
            margin: const EdgeInsets.symmetric(horizontal: 20),
            decoration: BoxDecoration(
              color: Colors.grey.shade200,
              borderRadius: BorderRadius.circular(25),
            ),
            child: TabBar(
              indicator: BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.circular(25),
                boxShadow: [
                  BoxShadow(
                    color: Colors.black.withValues(alpha: 0.1),
                    blurRadius: 4,
                  ),
                ],
              ),
              labelColor: AppColors.primary,
              unselectedLabelColor: Colors.grey,
              dividerColor: Colors.transparent,
              labelStyle: const TextStyle(fontWeight: FontWeight.bold),
              tabs: const [
                Tab(text: "مُلاك العقارات"),
                Tab(text: "المستأجرين"),
              ],
            ),
          ),

          const SizedBox(height: 15),

          Expanded(
            child: TabBarView(
              children: [
                _buildList(
                  list: controller.pendingOwners,
                  controller: controller,
                  emptyText: "لا توجد طلبات ملاك معلقة",
                  isOwnerTab: true,
                ),
                _buildList(
                  list: controller.pendingRenters,
                  controller: controller,
                  emptyText: "لا توجد طلبات مستأجرين معلقة",
                  isOwnerTab: false,
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildList({
    required RxList<UserModel> list,
    required AdminController controller,
    required String emptyText,
    required bool isOwnerTab,
  }) {
    return Obx(() {
      if (controller.isLoading.value && list.isEmpty) {
        return const Center(child: CircularProgressIndicator());
      }

      if (list.isEmpty) {
        return Center(
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Icon(Icons.inbox_rounded, size: 60, color: Colors.grey.shade300),
              const SizedBox(height: 10),
              Text(emptyText, style: TextStyle(color: Colors.grey.shade600)),
            ],
          ),
        );
      }

      return RefreshIndicator(
        onRefresh: () async {
          await controller.fetchAllPendingData();
        },
        child: ListView.builder(
          padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 5),
          itemCount: list.length,
          itemBuilder: (context, index) {
            final user = list[index];
            return RequestItemCard(
              user: user,
              isLoading: controller.isLoading.value,
              onAccept: () {
                controller.approveUser(
                  user.id!,
                  user.role ?? (isOwnerTab ? 'owner' : 'renter'),
                );
              },
              onReject: () {
                controller.rejectUser(
                  user.id!,
                  user.role ?? (isOwnerTab ? 'owner' : 'renter'),
                );
              },
            );
          },
        ),
      );
    });
  }
}
