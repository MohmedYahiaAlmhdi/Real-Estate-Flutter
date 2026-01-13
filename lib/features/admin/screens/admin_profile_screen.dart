import 'dart:io';

import 'package:flutter/foundation.dart' show kIsWeb;
import 'package:flutter/material.dart';
import 'package:get/get.dart';

import '../controllers/admin_controller.dart';

class AdminProfileScreen extends StatelessWidget {
  const AdminProfileScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final AdminController controller = Get.find();
    final isDark = context.isDarkMode;
    final theme = context.theme;

    return Center(
      child: RefreshIndicator(
        onRefresh: controller.refreshProfile,
        color: theme.colorScheme.primary,
        backgroundColor: theme.cardColor,
        child: SingleChildScrollView(
          physics: const AlwaysScrollableScrollPhysics(),
          child: Container(
            width: context.width > 600 ? 600 : context.width * 0.95,
            padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 32),
            margin: const EdgeInsets.symmetric(vertical: 20),
            decoration: BoxDecoration(
              color: theme.cardColor,
              borderRadius: BorderRadius.circular(28),
              border: isDark ? Border.all(color: Colors.white10) : null,
              boxShadow: [
                BoxShadow(
                  color: isDark ? Colors.black45 : Colors.black12,
                  blurRadius: 20,
                  offset: const Offset(0, 8),
                ),
              ],
            ),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                Text(
                  "الملف الشخصي",
                  style: theme.textTheme.headlineSmall?.copyWith(
                    fontWeight: FontWeight.bold,
                    color: theme.colorScheme.primary,
                  ),
                ),
                const SizedBox(height: 30),

                Stack(
                  alignment: Alignment.bottomRight,
                  children: [
                    Container(
                      padding: const EdgeInsets.all(4),
                      decoration: BoxDecoration(
                        shape: BoxShape.circle,
                        border: Border.all(
                          color: theme.colorScheme.primary.withValues(
                            alpha: 0.5,
                          ),
                          width: 2,
                        ),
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
                        } else if (controller.currentProfileUrl.value != null) {
                          imageProvider = NetworkImage(
                            controller.currentProfileUrl.value!,
                          );
                        }

                        return CircleAvatar(
                          key: ValueKey(controller.currentProfileUrl.value),
                          radius: 65,
                          backgroundColor: theme.scaffoldBackgroundColor,
                          backgroundImage: imageProvider,
                          child: imageProvider == null
                              ? Icon(
                                  Icons.person,
                                  size: 60,
                                  color: theme.hintColor,
                                )
                              : null,
                        );
                      }),
                    ),
                    InkWell(
                      onTap: controller.pickImage,
                      borderRadius: BorderRadius.circular(50),
                      child: Container(
                        padding: const EdgeInsets.all(10),
                        decoration: BoxDecoration(
                          color: theme.colorScheme.primary,
                          shape: BoxShape.circle,
                          border: Border.all(color: theme.cardColor, width: 3),
                        ),
                        child: const Icon(
                          Icons.camera_alt,
                          color: Colors.white,
                          size: 22,
                        ),
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 40),

                _buildModernTextField(
                  context,
                  label: "الاسم الأول",
                  controller: controller.firstNameController,
                  icon: Icons.person_outline,
                ),
                const SizedBox(height: 20),
                _buildModernTextField(
                  context,
                  label: "اسم العائلة",
                  controller: controller.lastNameController,
                  icon: Icons.family_restroom,
                ),
                const SizedBox(height: 20),
                _buildModernTextField(
                  context,
                  label: "رقم الهاتف",
                  controller: controller.phoneController,
                  icon: Icons.phone_android,
                  isPhone: true,
                ),
                const SizedBox(height: 40),

                SizedBox(
                  width: double.infinity,
                  height: 56,
                  child: Obx(
                    () => ElevatedButton(
                      onPressed: controller.isLoading.value
                          ? null
                          : controller.updateAdminProfile,
                      style: ElevatedButton.styleFrom(
                        backgroundColor: theme.colorScheme.primary,
                        foregroundColor: Colors.white,
                        elevation: 4,
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(16),
                        ),
                      ),
                      child: controller.isLoading.value
                          ? const SizedBox(
                              height: 24,
                              width: 24,
                              child: CircularProgressIndicator(
                                color: Colors.white,
                                strokeWidth: 2,
                              ),
                            )
                          : const Text(
                              "حفظ التغييرات",
                              style: TextStyle(
                                fontSize: 18,
                                fontWeight: FontWeight.bold,
                              ),
                            ),
                    ),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildModernTextField(
    BuildContext context, {
    required String label,
    required TextEditingController controller,
    required IconData icon,
    bool isPhone = false,
  }) {
    final theme = context.theme;
    return TextField(
      controller: controller,
      keyboardType: isPhone ? TextInputType.phone : TextInputType.text,
      decoration: InputDecoration(
        labelText: label,
        prefixIcon: Icon(icon, color: theme.colorScheme.primary),
        filled: true,
        fillColor: theme.scaffoldBackgroundColor,
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(16),
          borderSide: BorderSide.none,
        ),
        focusedBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(16),
          borderSide: BorderSide(color: theme.colorScheme.primary, width: 2),
        ),
        contentPadding: const EdgeInsets.symmetric(
          horizontal: 20,
          vertical: 18,
        ),
      ),
    );
  }
}
