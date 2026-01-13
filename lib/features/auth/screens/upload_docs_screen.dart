import 'package:flutter/material.dart';
import 'package:get/get.dart';

import '../../../../core/constants/app_colors.dart';
import '../../../../shared/widgets/dashed_border_painter.dart';
import '../../../../shared/widgets/premium_button.dart';
import '../controllers/auth_controller.dart';

class UploadDocsScreen extends StatelessWidget {
  const UploadDocsScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final controller = Get.find<AuthController>();

    return Scaffold(
      appBar: AppBar(title: const Text("توثيق الهوية")),

      body: LayoutBuilder(
        builder: (context, constraints) {
          return SingleChildScrollView(
            padding: const EdgeInsets.all(24),
            child: ConstrainedBox(
              constraints: BoxConstraints(
                minHeight: constraints.maxHeight - 48,
              ),
              child: IntrinsicHeight(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const Text(
                      "لضمان الأمان، يرجى رفع الهوية",
                      style: TextStyle(color: Colors.grey),
                    ),
                    const SizedBox(height: 30),
                    const Text(
                      "الوجه الأمامي",
                      style: TextStyle(fontWeight: FontWeight.bold),
                    ),
                    const SizedBox(height: 10),
                    Obx(
                      () => _buildUploadZone(
                        context,
                        isUploaded: controller.idFrontImage.value != null,
                        onTap: () => controller.pickImage('front'),
                      ),
                    ),
                    const SizedBox(height: 20),
                    const Text(
                      "الوجه الخلفي",
                      style: TextStyle(fontWeight: FontWeight.bold),
                    ),
                    const SizedBox(height: 10),
                    Obx(
                      () => _buildUploadZone(
                        context,
                        isUploaded: controller.idBackImage.value != null,
                        onTap: () => controller.pickImage('back'),
                      ),
                    ),

                    const Spacer(),
                    const SizedBox(height: 20),

                    Obx(
                      () => PremiumButton(
                        text: "إتمام التسجيل",
                        isLoading: controller.isLoading.value,
                        onPressed: controller.completeRegistration,
                      ),
                    ),
                  ],
                ),
              ),
            ),
          );
        },
      ),
    );
  }

  Widget _buildUploadZone(
    BuildContext context, {
    required bool isUploaded,
    required VoidCallback onTap,
  }) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        height: 140,
        width: double.infinity,
        decoration: BoxDecoration(
          color: isUploaded
              ? Colors.green.withValues(alpha: 0.1)
              : Colors.white,
          borderRadius: BorderRadius.circular(20),
        ),
        child: CustomPaint(
          painter: isUploaded ? null : DashedBorderPainter(),
          child: Center(
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Icon(
                  isUploaded ? Icons.check_circle : Icons.cloud_upload_outlined,
                  size: 40,
                  color: isUploaded ? Colors.green : AppColors.primary,
                ),
                const SizedBox(height: 10),
                Text(
                  isUploaded ? "تم الرفع" : "اضغط للرفع",
                  style: TextStyle(
                    color: isUploaded ? Colors.green : Colors.grey,
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
