import 'package:flutter/material.dart';
import 'package:get/get.dart';

import '../../../../core/constants/app_colors.dart';
import '../../auth/controllers/auth_controller.dart';
import '../controllers/admin_controller.dart';

class AdminSidebar extends StatelessWidget {
  final bool isDrawer;
  const AdminSidebar({super.key, required this.isDrawer});

  @override
  Widget build(BuildContext context) {
    final AdminController controller = Get.find();
    final AuthController authCtrl = Get.isRegistered<AuthController>()
        ? Get.find()
        : Get.put(AuthController());

    return Container(
      width: 250,
      color: AppColors.primary,
      child: Column(
        children: [
          const SizedBox(height: 40),
          const Icon(
            Icons.admin_panel_settings,
            size: 60,
            color: AppColors.secondary,
          ),
          const SizedBox(height: 10),
          const Text(
            "ELITE ADMIN",
            style: TextStyle(
              color: Colors.white,
              fontSize: 20,
              fontWeight: FontWeight.bold,
            ),
          ),
          const SizedBox(height: 40),
          Expanded(
            child: ListView(
              padding: EdgeInsets.zero,
              children: [
                _buildNavItem(controller, Icons.dashboard, "لوحة التحكم", 0),
                _buildNavItem(controller, Icons.people, "المستخدمين", 1),
                _buildNavItem(controller, Icons.verified_user, "الطلبات", 2),
                _buildNavItem(controller, Icons.apartment, "الشقق", 3),
                _buildNavItem(controller, Icons.book_online, "الحجوزات", 4),
                _buildNavItem(controller, Icons.person, "البروفايل", 5),
              ],
            ),
          ),
          const Divider(color: Colors.white24),
          ListTile(
            leading: const Icon(Icons.logout, color: Colors.redAccent),
            title: const Text(
              "خروج",
              style: TextStyle(color: Colors.redAccent),
            ),
            onTap: () => authCtrl.logout(),
          ),
          const SizedBox(height: 20),
        ],
      ),
    );
  }

  Widget _buildNavItem(
    AdminController controller,
    IconData icon,
    String title,
    int index,
  ) {
    return Obx(() {
      final isSelected = controller.selectedIndex.value == index;
      return Container(
        color: isSelected
            ? Colors.white.withValues(alpha: 0.1)
            : Colors.transparent,
        child: ListTile(
          leading: Icon(
            icon,
            color: isSelected ? AppColors.secondary : Colors.white70,
          ),
          title: Text(
            title,
            style: TextStyle(
              color: isSelected ? Colors.white : Colors.white70,
              fontWeight: isSelected ? FontWeight.bold : FontWeight.normal,
            ),
          ),
          onTap: () {
            controller.changePage(index);
            if (isDrawer) Get.back();
          },
        ),
      );
    });
  }
}
