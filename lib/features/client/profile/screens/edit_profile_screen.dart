import 'dart:io'; // ✅ للموبايل

import 'package:flutter/foundation.dart'; // ✅ للويب kIsWeb
import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:uni_pro_real_estate/features/auth/controllers/auth_controller.dart';

import '../../../../core/constants/app_colors.dart';
import '../../../../shared/widgets/neu_input.dart';
import '../../../../shared/widgets/premium_button.dart';

class EditProfileScreen extends StatefulWidget {
  const EditProfileScreen({super.key});

  @override
  State<EditProfileScreen> createState() => _EditProfileScreenState();
}

class _EditProfileScreenState extends State<EditProfileScreen> {
  final AuthController authController = Get.find();

  late TextEditingController firstNameController;
  late TextEditingController lastNameController;
  late TextEditingController phoneController;

  @override
  void initState() {
    super.initState();
    final user = authController.user.value;
    firstNameController = TextEditingController(text: user?.firstName ?? "");
    lastNameController = TextEditingController(text: user?.lastName ?? "");
    phoneController = TextEditingController(text: user?.phone ?? "");

    // تصفير الصورة المختارة محلياً عند فتح الشاشة لتجنب عرض صور قديمة بالخطأ
    authController.profileImage.value = null;
  }

  @override
  void dispose() {
    firstNameController.dispose();
    lastNameController.dispose();
    phoneController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text("edit_profile_title".tr),
      ), // "تعديل الملف الشخصي"
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(24),
        child: Column(
          children: [
            // صورة المستخدم (قابلة للتعديل)
            Stack(
              children: [
                // ✅✅ بداية الكود المصحح والمدرع ✅✅
                Obx(() {
                  // 1. إذا اختار المستخدم صورة جديدة من جهازه (نعرضها فوراً)
                  if (authController.profileImage.value != null) {
                    return Container(
                      width: 120, // القطر (60 * 2)
                      height: 120,
                      decoration: BoxDecoration(
                        shape: BoxShape.circle,
                        color: Colors.grey[200],
                        border: Border.all(color: AppColors.primary, width: 2),
                      ),
                      child: ClipOval(
                        child: kIsWeb
                            ? Image.network(
                                authController.profileImage.value!.path,
                                fit: BoxFit.cover,
                                width: 120,
                                height: 120,
                              )
                            : Image.file(
                                File(authController.profileImage.value!.path),
                                fit: BoxFit.cover,
                                width: 120,
                                height: 120,
                              ),
                      ),
                    );
                  }
                  // 2. إذا لم يختر صورة جديدة، نعرض الصورة الحالية من السيرفر
                  else {
                    return Container(
                      width: 120,
                      height: 120,
                      decoration: BoxDecoration(
                        shape: BoxShape.circle,
                        color: Colors.grey[200],
                        border: Border.all(
                          color: Colors.grey.shade300,
                          width: 2,
                        ),
                      ),
                      child: ClipOval(
                        child:
                            authController.user.value?.profilePhotoUrl != null
                            ? Image.network(
                                authController.user.value!.profilePhotoUrl!,
                                fit: BoxFit.cover,
                                width: 120,
                                height: 120,

                                // 👇👇 هذا الجزء يحل مشكلة اختفاء الصورة أو الخطأ الأحمر 👇👇
                                errorBuilder: (context, error, stackTrace) {
                                  return const Icon(
                                    Icons.person,
                                    size: 60,
                                    color: Colors.grey,
                                  );
                                },
                                // 👇 يظهر مؤشر تحميل أثناء جلب الصورة
                                loadingBuilder:
                                    (context, child, loadingProgress) {
                                      if (loadingProgress == null) return child;
                                      return const Center(
                                        child: CircularProgressIndicator(
                                          strokeWidth: 2,
                                        ),
                                      );
                                    },
                              )
                            // إذا لم يكن لديه صورة أصلاً
                            : const Icon(
                                Icons.person,
                                size: 60,
                                color: Colors.grey,
                              ),
                      ),
                    );
                  }
                }),

                // ✅✅ نهاية الكود المصحح ✅✅
                Positioned(
                  bottom: 0,
                  right: 0,
                  child: GestureDetector(
                    onTap: () => authController.pickImage('profile'),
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
                ),
              ],
            ),
            const SizedBox(height: 40),

            // حقل الاسم الأول
            NeuInput(
              hint: "first_name".tr, // "الاسم الأول"
              icon: Icons.person,
              controller: firstNameController,
            ),
            const SizedBox(height: 20),

            // حقل الاسم الأخير
            NeuInput(
              hint: "last_name".tr, // "الاسم الأخير"
              icon: Icons.person_outline,
              controller: lastNameController,
            ),
            const SizedBox(height: 20),

            // حقل الهاتف
            NeuInput(
              hint: "phone_hint".tr, // "رقم الهاتف" (موجود مسبقاً في الترجمة)
              icon: Icons.phone,
              controller: phoneController,
              type: TextInputType.phone,
            ),
            const SizedBox(height: 50),

            // زر الحفظ
            Obx(
              () => PremiumButton(
                text: "save_changes".tr, // "حفظ التعديلات"
                isLoading: authController.isLoading.value,
                onPressed: () {
                  authController.updateProfile(
                    fname: firstNameController.text,
                    lname: lastNameController.text,
                    phone: phoneController.text,
                  );
                },
              ),
            ),
          ],
        ),
      ),
    );
  }
}
