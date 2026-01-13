import 'dart:io';

import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:flutter_animate/flutter_animate.dart';
import 'package:get/get.dart';

import '../../../../core/constants/app_colors.dart';
import '../../../../shared/widgets/neu_card.dart';
import '../../../../shared/widgets/neu_input.dart';
import '../../../../shared/widgets/premium_button.dart';
import '../controllers/auth_controller.dart';

class RegisterInfoScreen extends StatelessWidget {
  const RegisterInfoScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final AuthController controller = Get.find();

    return Scaffold(
      appBar: AppBar(
        title: const Text("إكمال التسجيل"),
        backgroundColor: Colors.transparent,
        elevation: 0,
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(24),
        child: Column(
          children: [
            GestureDetector(
              onTap: () => controller.pickImage('profile'),
              child: Stack(
                children: [
                  Container(
                    padding: const EdgeInsets.all(5),
                    decoration: BoxDecoration(
                      shape: BoxShape.circle,
                      color: context.theme.cardColor,
                      boxShadow: [
                        BoxShadow(
                          color: Colors.black.withValues(alpha: 0.1),
                          blurRadius: 10,
                          offset: const Offset(0, 5),
                        ),
                      ],
                    ),
                    child: Obx(() {
                      ImageProvider? imageProvider;
                      if (controller.profileImage.value != null) {
                        if (kIsWeb) {
                          imageProvider = NetworkImage(
                            controller.profileImage.value!.path,
                          );
                        } else {
                          imageProvider = FileImage(
                            File(controller.profileImage.value!.path),
                          );
                        }
                      }
                      return CircleAvatar(
                        radius: 60,
                        backgroundColor: Colors.grey[200],
                        backgroundImage: imageProvider,
                        child: controller.profileImage.value == null
                            ? const Icon(
                                Icons.person,
                                size: 60,
                                color: Colors.grey,
                              )
                            : null,
                      );
                    }),
                  ),
                  Positioned(
                    bottom: 0,
                    right: 0,
                    child: Container(
                      padding: const EdgeInsets.all(8),
                      decoration: const BoxDecoration(
                        color: AppColors.primary,
                        shape: BoxShape.circle,
                      ),
                      child: const Icon(
                        Icons.camera_alt,
                        color: Colors.white,
                        size: 20,
                      ),
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 40),

            NeuCard(
              padding: const EdgeInsets.all(20),
              child: Column(
                children: [
                  NeuInput(
                    hint: "الاسم الأول",
                    icon: Icons.person_outline,
                    controller: controller.firstNameController,
                  ),
                  const SizedBox(height: 20),
                  NeuInput(
                    hint: "الاسم الأخير",
                    icon: Icons.person_outline,
                    controller: controller.lastNameController,
                  ),
                  const SizedBox(height: 20),

                  NeuInput(
                    hint: "البريد الإلكتروني",
                    icon: Icons.email_outlined,
                    type: TextInputType.emailAddress,
                    controller: controller.emailController,
                  ),
                  const SizedBox(height: 20),

                  GestureDetector(
                    onTap: () => controller.selectDate(context),
                    child: AbsorbPointer(
                      child: NeuInput(
                        hint: "تاريخ الميلاد",
                        icon: Icons.calendar_today,
                        controller: controller.dobController,
                        type: TextInputType.datetime,
                      ),
                    ),
                  ),
                  const SizedBox(height: 20),
                  NeuInput(
                    hint: "كلمة المرور",
                    icon: Icons.lock_outline,
                    isPassword: true,
                    controller: controller.passwordController,
                  ),
                  const SizedBox(height: 20),
                  NeuInput(
                    hint: "تأكيد كلمة المرور",
                    icon: Icons.lock_clock,
                    isPassword: true,
                    controller: controller.passwordConfirmController,
                  ),
                ],
              ),
            ).animate().fadeIn().slideY(begin: 0.2, end: 0),

            const SizedBox(height: 30),

            Row(
              children: [
                Expanded(
                  child: Obx(
                    () => _RoleCard(
                      title: "مستأجر",
                      icon: Icons.home_outlined,
                      isSelected: controller.selectedRole.value == 'renter',
                      onTap: () => controller.setRole('renter'),
                    ),
                  ),
                ),
                const SizedBox(width: 15),
                Expanded(
                  child: Obx(
                    () => _RoleCard(
                      title: "مالك",
                      icon: Icons.key,
                      isSelected: controller.selectedRole.value == 'owner',
                      onTap: () => controller.setRole('owner'),
                    ),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 50),

            PremiumButton(
              text: "التالي",
              onPressed: controller.savePersonalInfo,
            ),
          ],
        ),
      ),
    );
  }
}

class _RoleCard extends StatelessWidget {
  final String title;
  final IconData icon;
  final bool isSelected;
  final VoidCallback onTap;

  const _RoleCard({
    required this.title,
    required this.icon,
    required this.isSelected,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 300),
        padding: const EdgeInsets.symmetric(vertical: 20),
        decoration: BoxDecoration(
          color: isSelected ? AppColors.primary : Colors.white,
          borderRadius: BorderRadius.circular(15),
          border: Border.all(
            color: isSelected
                ? AppColors.primary
                : Colors.grey.withValues(alpha: 0.2),
          ),
        ),
        child: Column(
          children: [
            Icon(icon, color: isSelected ? Colors.white : Colors.grey),
            const SizedBox(height: 10),
            Text(
              title,
              style: TextStyle(color: isSelected ? Colors.white : Colors.grey),
            ),
          ],
        ),
      ),
    );
  }
}
