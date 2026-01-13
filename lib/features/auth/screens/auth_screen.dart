import 'package:flutter/material.dart';
import 'package:flutter_animate/flutter_animate.dart';
import 'package:get/get.dart';

import '../../../../core/constants/app_colors.dart';
import '../../../../shared/widgets/neu_card.dart';
import '../../../../shared/widgets/neu_input.dart';
import '../../../../shared/widgets/premium_button.dart';
import '../controllers/auth_controller.dart';

class AuthScreen extends StatelessWidget {
  const AuthScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final controller = Get.isRegistered<AuthController>()
        ? Get.find<AuthController>()
        : Get.put(AuthController());

    return Scaffold(
      backgroundColor: context.theme.scaffoldBackgroundColor,
      body: SingleChildScrollView(
        child: SizedBox(
          height: MediaQuery.of(context).size.height,
          child: Stack(
            children: [
              Container(
                height: 400,
                decoration: const BoxDecoration(
                  gradient: LinearGradient(
                    begin: Alignment.topCenter,
                    end: Alignment.bottomCenter,
                    colors: [AppColors.primary, Color(0xFF283593)],
                  ),
                  borderRadius: BorderRadius.vertical(
                    bottom: Radius.circular(60),
                  ),
                ),
                child: Center(
                  child: Column(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      const Icon(
                        Icons.apartment,
                        size: 60,
                        color: Colors.white,
                      ).animate().scale(curve: Curves.easeOutBack),
                      const SizedBox(height: 15),
                      const Text(
                        "ELITE",
                        style: TextStyle(
                          color: Colors.white,
                          fontSize: 30,
                          fontWeight: FontWeight.bold,
                          letterSpacing: 5,
                        ),
                      ).animate().fadeIn(delay: 300.ms),
                    ],
                  ),
                ),
              ),

              Positioned(
                top: 280,
                left: 20,
                right: 20,
                child: Column(
                  children: [
                    NeuCard(
                      padding: const EdgeInsets.all(25),
                      child: Column(
                        children: [
                          Obx(
                            () => Row(
                              children: [
                                _AuthTab(
                                  title: "تسجيل دخول",
                                  isActive: controller.isLoginMode.value,
                                  onTap: () => controller.toggleAuthMode(true),
                                ),
                                _AuthTab(
                                  title: "إنشاء حساب",
                                  isActive: !controller.isLoginMode.value,
                                  onTap: () => controller.toggleAuthMode(false),
                                ),
                              ],
                            ),
                          ),

                          const SizedBox(height: 30),

                          NeuInput(
                            hint: 'رقم الهاتف',
                            icon: Icons.phone_android,
                            type: TextInputType.phone,
                            controller: controller.phoneController,
                            isPassword: false,
                          ),
                          const SizedBox(height: 20),

                          Obx(() {
                            if (controller.isLoginMode.value) {
                              return NeuInput(
                                hint: "كلمة المرور",
                                icon: Icons.lock_outline,
                                controller: controller.passwordController,
                                isPassword: true,
                              );
                            } else {
                              return NeuInput(
                                hint: "البريد الإلكتروني (لاستلام الرمز)",
                                icon: Icons.email_outlined,
                                type: TextInputType.emailAddress,
                                controller: controller.emailController,
                                isPassword: false,
                              ).animate().fadeIn();
                            }
                          }),

                          Obx(
                            () => controller.isLoginMode.value
                                ? Align(
                                    alignment: Alignment.centerLeft,
                                    child: TextButton(
                                      onPressed: () {
                                        Get.snackbar(
                                          "تنبيه",
                                          "سيتم تحويلك تلقائياً فور موافقة الإدارة",
                                        );
                                      },
                                      child: const Text(
                                        "نسيت كلمة المرور؟",
                                        style: TextStyle(
                                          fontSize: 12,
                                          color: Colors.grey,
                                        ),
                                      ),
                                    ),
                                  )
                                : const SizedBox(height: 20),
                          ),

                          const SizedBox(height: 10),

                          Obx(
                            () => PremiumButton(
                              text: controller.isLoginMode.value
                                  ? "دخول"
                                  : "إرسال الرمز",
                              isLoading: controller.isLoading.value,
                              onPressed: () => controller.submitAuth(),
                            ),
                          ),

                          const SizedBox(height: 20),

                          const Text(
                            "أو تابع عبر",
                            style: TextStyle(color: Colors.grey, fontSize: 12),
                          ),
                          const SizedBox(height: 15),
                          Row(
                            mainAxisAlignment: MainAxisAlignment.center,
                            children: const [
                              _SocialBtn(icon: Icons.apple),
                              SizedBox(width: 20),
                              _SocialBtn(
                                icon: Icons.g_mobiledata,
                                color: Colors.red,
                              ),
                            ],
                          ),
                        ],
                      ),
                    ).animate().slideY(begin: 0.2, end: 0, duration: 500.ms),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _AuthTab extends StatelessWidget {
  final String title;
  final bool isActive;
  final VoidCallback onTap;
  const _AuthTab({
    required this.title,
    required this.isActive,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return Expanded(
      child: GestureDetector(
        onTap: onTap,
        child: Column(
          children: [
            Text(
              title,
              style: TextStyle(
                fontSize: 16,
                fontWeight: FontWeight.bold,
                color: isActive ? AppColors.primary : Colors.grey,
              ),
            ),
            const SizedBox(height: 8),
            AnimatedContainer(
              duration: const Duration(milliseconds: 300),
              height: 3,
              width: isActive ? 60 : 0,
              decoration: BoxDecoration(
                color: AppColors.secondary,
                borderRadius: BorderRadius.circular(10),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _SocialBtn extends StatelessWidget {
  final IconData icon;
  final Color color;
  const _SocialBtn({required this.icon, this.color = Colors.black});
  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(10),
      decoration: BoxDecoration(
        shape: BoxShape.circle,
        color: Colors.white,
        boxShadow: [BoxShadow(color: Colors.black12, blurRadius: 5)],
        border: Border.all(color: Colors.grey.shade200),
      ),
      child: Icon(icon, color: color, size: 30),
    );
  }
}
