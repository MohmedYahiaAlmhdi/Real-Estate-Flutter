import 'dart:io';

import 'package:flutter/foundation.dart' show kIsWeb;
import 'package:flutter/material.dart';
import 'package:get/get.dart';

import '../../../../core/services/settings_service.dart';
import '../controllers/admin_controller.dart';

class AdminHeader extends StatelessWidget {
  final VoidCallback? onMenuTap;
  final bool showMenuButton;
  const AdminHeader({super.key, this.onMenuTap, this.showMenuButton = false});

  @override
  Widget build(BuildContext context) {
    final SettingsService settings = Get.find();
    final AdminController controller = Get.find();

    return Container(
      height: 70,
      padding: const EdgeInsets.symmetric(horizontal: 20),
      decoration: BoxDecoration(
        color: context.theme.cardColor,
        boxShadow: [
          BoxShadow(color: Colors.black.withValues(alpha: 0.05), blurRadius: 5),
        ],
      ),
      child: Row(
        children: [
          if (showMenuButton) ...[
            IconButton(icon: const Icon(Icons.menu), onPressed: onMenuTap),
            const SizedBox(width: 10),
          ],
          const Text(
            "لوحة الإدارة",
            style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold),
          ),
          const Spacer(),
          IconButton(
            icon: Icon(
              settings.isDarkMode.value ? Icons.light_mode : Icons.dark_mode,
            ),
            onPressed: settings.toggleTheme,
          ),
          const SizedBox(width: 10),

          Obx(() {
            ImageProvider? imageProvider;

            if (controller.profileImage.value != null) {
              imageProvider = kIsWeb
                  ? NetworkImage(controller.profileImage.value!.path)
                  : FileImage(File(controller.profileImage.value!.path))
                        as ImageProvider;
            } else if (controller.currentProfileUrl.value != null) {
              imageProvider = NetworkImage(controller.currentProfileUrl.value!);
            }

            return CircleAvatar(
              key: ValueKey(controller.currentProfileUrl.value),

              radius: 20,
              backgroundColor: Colors.grey.shade300,
              backgroundImage: imageProvider,
              onBackgroundImageError: (_, _) {},
              child: imageProvider == null
                  ? const Icon(Icons.person, color: Colors.grey)
                  : null,
            );
          }),
        ],
      ),
    );
  }
}
