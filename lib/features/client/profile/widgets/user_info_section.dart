import 'package:flutter/material.dart';
import 'package:flutter_animate/flutter_animate.dart';
import 'package:get/get.dart';

import '../../../../core/constants/app_colors.dart';
import '../../../auth/controllers/auth_controller.dart';

class UserInfoSection extends StatelessWidget {
  final AuthController authController;

  const UserInfoSection({super.key, required this.authController});

  @override
  Widget build(BuildContext context) {
    return Obx(
      () => Column(
        children: [
          Text(
            authController.user.value?.name ?? "Guest User",
            style: TextStyle(
              fontSize: 24,
              fontWeight: FontWeight.bold,
              color: context.theme.textTheme.bodyLarge?.color,
            ),
          ),
          const SizedBox(height: 5),
          Text(
            authController.user.value?.phone ?? "",
            style: TextStyle(
              fontSize: 16,
              color: Colors.grey[600],
              fontWeight: FontWeight.w500,
            ),
          ),
          if (authController.user.value?.role == 'admin')
            Container(
              margin: const EdgeInsets.only(top: 10),
              padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 4),
              decoration: BoxDecoration(
                color: AppColors.primary.withValues(alpha: 0.1),
                borderRadius: BorderRadius.circular(20),
              ),
              child: const Text(
                "Admin Account",
                style: TextStyle(
                  color: AppColors.primary,
                  fontWeight: FontWeight.bold,
                  fontSize: 12,
                ),
              ),
            ),
        ],
      ).animate().fadeIn(delay: 300.ms).slideY(begin: 0.2, end: 0),
    );
  }
}
