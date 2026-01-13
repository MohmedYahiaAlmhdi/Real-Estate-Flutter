import 'package:flutter/material.dart';
import 'package:flutter_animate/flutter_animate.dart';
import 'package:get/get.dart';

import '../../../../core/constants/app_colors.dart';
import '../../../../core/services/settings_service.dart';
import '../../../../shared/widgets/neu_card.dart';
import '../../../auth/controllers/auth_controller.dart';
import '../../../owner/properties/screens/my_properties_screen.dart'; // استيراد شاشة المالك
// استيراد المكونات التي أنشأناها
import '../widgets/profile_header.dart';
import '../widgets/profile_menu_item.dart';
import '../widgets/profile_section_title.dart';
import '../widgets/user_info_section.dart';
import 'edit_profile_screen.dart';
import 'my_documents_screen.dart';

class ProfileScreen extends StatelessWidget {
  const ProfileScreen({super.key});

  @override
  Widget build(BuildContext context) {
    // الحقن
    final SettingsService settings = Get.find();

    // استخدام putOrFind لضمان وجود AuthController
    final AuthController auth = Get.isRegistered<AuthController>()
        ? Get.find()
        : Get.put(AuthController());

    return Scaffold(
      body: SingleChildScrollView(
        child: Column(
          children: [
            // 1. الرأس
            ProfileHeader(authController: auth),

            const SizedBox(height: 60),

            // 2. معلومات المستخدم
            UserInfoSection(authController: auth),

            const SizedBox(height: 30),

            // 3. القوائم والإعدادات
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 20),
              child: Column(
                children: [
                  // --- قسم خاص للمالك (يظهر بشرط) ---
                  Obx(() {
                    // يمكنك استخدام الشرط (role == 'owner')، هنا مثال للتفعيل
                    if (auth.user.value?.role == 'owner') {
                      return Column(
                        children: [
                          ProfileSectionTitle(
                            title: "owner_panel".tr,
                          ), // "لوحة المالك"
                          NeuCard(
                            padding: EdgeInsets.zero,
                            child: Column(
                              children: [
                                ProfileMenuItem(
                                  icon: Icons.business,
                                  title: "manage_my_properties"
                                      .tr, // "إدارة عقاراتي"
                                  showDivider: false,
                                  onTap: () =>
                                      Get.to(() => const MyPropertiesScreen()),
                                ),
                              ],
                            ),
                          ).animate().fadeIn(delay: 200.ms).slideX(),
                          const SizedBox(height: 25),
                        ],
                      );
                    }
                    return const SizedBox.shrink();
                  }),

                  // --- قسم الحساب ---
                  ProfileSectionTitle(title: "account".tr), // "الحساب"
                  NeuCard(
                    padding: EdgeInsets.zero,
                    child: Column(
                      children: [
                        ProfileMenuItem(
                          icon: Icons.person_outline,
                          title: "edit_profile_menu".tr, // "تعديل البيانات"
                          onTap: () => Get.to(() => const EditProfileScreen()),
                        ),
                        ProfileMenuItem(
                          icon: Icons.description_outlined,
                          title: "attached_documents".tr, // "المستندات المرفقة"
                          showDivider: false,
                          onTap: () => Get.to(() => const MyDocumentsScreen()),
                        ),
                      ],
                    ),
                  ).animate().fadeIn(delay: 300.ms).slideX(),

                  const SizedBox(height: 25),

                  // --- قسم الإعدادات ---
                  ProfileSectionTitle(title: "settings".tr),
                  NeuCard(
                    padding: EdgeInsets.zero,
                    child: Column(
                      children: [
                        ProfileMenuItem(
                          icon: Icons.dark_mode_outlined,
                          title: 'dark_mode'.tr,
                          trailing: Obx(
                            () => Switch(
                              value: settings.isDarkMode.value,
                              activeThumbColor: AppColors.secondary,
                              onChanged: (val) => settings.toggleTheme(),
                            ),
                          ),
                        ),
                        ProfileMenuItem(
                          icon: Icons.language_outlined,
                          title: 'language'.tr,
                          trailing: Obx(
                            () => DropdownButton<String>(
                              value: settings.currentLang.value,
                              underline: const SizedBox(),
                              icon: const Icon(
                                Icons.keyboard_arrow_down,
                                color: Colors.grey,
                              ),
                              items: const [
                                DropdownMenuItem(
                                  value: 'ar',
                                  child: Text("العربية"),
                                ),
                                DropdownMenuItem(
                                  value: 'en',
                                  child: Text("English"),
                                ),
                              ],
                              onChanged: (v) => settings.changeLanguage(v!),
                            ),
                          ),
                        ),
                        ProfileMenuItem(
                          icon: Icons.notifications_outlined,
                          title: "notifications".tr, // "الإشعارات"
                          showDivider: false, // آخر عنصر لا يحتاج فاصل
                          trailing: Switch(
                            value: true,
                            activeThumbColor: AppColors.secondary,
                            onChanged: (val) {},
                          ),
                        ),
                      ],
                    ),
                  ).animate().fadeIn(delay: 400.ms).slideX(),

                  const SizedBox(height: 25),

                  // --- قسم الدعم ---
                  ProfileSectionTitle(
                    title: "support_help".tr,
                  ), // "الدعم والمساعدة"
                  NeuCard(
                    padding: EdgeInsets.zero,
                    child: Column(
                      children: [
                        ProfileMenuItem(
                          icon: Icons.headset_mic_outlined,
                          title: "contact_us".tr, // "تواصل معنا"
                          onTap: () {},
                        ),
                        ProfileMenuItem(
                          icon: Icons.privacy_tip_outlined,
                          title: "privacy_policy".tr, // "سياسة الخصوصية"
                          onTap: () {},
                        ),
                        ProfileMenuItem(
                          icon: Icons.info_outline,
                          title: "about_app".tr, // "عن التطبيق"
                          showDivider: false,
                          onTap: () {},
                        ),
                      ],
                    ),
                  ).animate().fadeIn(delay: 500.ms).slideX(),

                  const SizedBox(height: 30),

                  // --- زر تسجيل الخروج ---
                  NeuCard(
                    onTap: () => auth.logout(),
                    child: Row(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        const Icon(Icons.logout, color: AppColors.error),
                        const SizedBox(width: 10),
                        Text(
                          'logout'.tr,
                          style: const TextStyle(
                            color: AppColors.error,
                            fontSize: 16,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                      ],
                    ),
                  ).animate().fadeIn(delay: 600.ms),

                  const SizedBox(height: 40),

                  Text(
                    "${"version".tr} 1.0.0", // "الإصدار 1.0.0"
                    style: TextStyle(color: Colors.grey[400], fontSize: 12),
                  ),
                  const SizedBox(height: 20),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}
