import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:uni_pro_real_estate/features/admin/widgets/stat_card.dart';

import '../controllers/admin_controller.dart';

class DashboardScreen extends StatelessWidget {
  const DashboardScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final AdminController controller = Get.find();

    return SingleChildScrollView(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Text(
            "نظرة عامة",
            style: TextStyle(fontSize: 24, fontWeight: FontWeight.bold),
          ),
          const SizedBox(height: 20),
          Obx(
            () => GridView.count(
              crossAxisCount: context.width < 600 ? 2 : 4,
              shrinkWrap: true,
              crossAxisSpacing: 15,
              mainAxisSpacing: 15,
              childAspectRatio: 1.3,
              children: [
                StatCard(
                  title: "طلبات الملاك",
                  value: "${controller.pendingOwners.length}",
                  icon: Icons.vpn_key,
                  color: Colors.orange,
                ),
                StatCard(
                  title: "طلبات المستأجرين",
                  value: "${controller.pendingRenters.length}",
                  icon: Icons.people,
                  color: Colors.blue,
                ),
                StatCard(
                  title: "إجمالي المستخدمين",
                  value: "${controller.allUsers.length}",
                  icon: Icons.group,
                  color: Colors.green,
                ),
                StatCard(
                  title: "المعلقين",
                  value: "${controller.totalUsers.value}",
                  icon: Icons.pending_actions,
                  color: Colors.purple,
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
