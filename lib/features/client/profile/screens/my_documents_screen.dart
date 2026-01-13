import 'dart:io';

import 'package:flutter/foundation.dart'; // kIsWeb
import 'package:flutter/material.dart';
import 'package:get/get.dart';

import '../../../../core/constants/app_colors.dart';
import '../../../../shared/widgets/neu_card.dart';
import '../../../auth/controllers/auth_controller.dart';

class MyDocumentsScreen extends StatelessWidget {
  const MyDocumentsScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final AuthController controller = Get.find();

    return Scaffold(
      appBar: AppBar(
        // ✅ تم استخدام مفتاح الترجمة
        title: Text("my_documents".tr), // "مستنداتي"
      ),
      body: Padding(
        padding: const EdgeInsets.all(20),
        child: Obx(() {
          final user = controller.user.value;

          return Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                "personal_id".tr, // ✅ "الهوية الشخصية"
                style: const TextStyle(
                  fontSize: 18,
                  fontWeight: FontWeight.bold,
                ),
              ),
              const SizedBox(height: 20),

              // الوجه الأمامي
              _DocumentCard(
                title: "front_side".tr, // ✅ "الوجه الأمامي"
                // الأولوية للصورة المختارة محلياً، ثم للصورة القادمة من السيرفر
                imageFile: controller.idFrontImage.value,
                imageUrl: user?.idPhotoUrl,
                onTap: () {
                  // هنا يمكنك فتح ImagePreviewScreen
                },
              ),

              const SizedBox(height: 20),

              // الوجه الخلفي
              _DocumentCard(
                title: "back_side".tr, // ✅ "الوجه الخلفي"
                imageFile: controller.idBackImage.value,
                imageUrl: user?.idPhoto2Url,
                onTap: () {},
              ),
            ],
          );
        }),
      ),
    );
  }
}

class _DocumentCard extends StatelessWidget {
  final String title;
  final dynamic imageFile; // XFile?
  final String? imageUrl; // URL from server
  final VoidCallback onTap;

  const _DocumentCard({
    required this.title,
    this.imageFile,
    this.imageUrl,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return NeuCard(
      padding: const EdgeInsets.all(15),
      onTap: onTap,
      child: Row(
        children: [
          Container(
            width: 60,
            height: 60,
            decoration: BoxDecoration(
              color: Colors.grey[200],
              borderRadius: BorderRadius.circular(10),
            ),
            child: ClipRRect(
              borderRadius: BorderRadius.circular(10),
              child: _buildImage(),
            ),
          ),
          const SizedBox(width: 15),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  title,
                  style: const TextStyle(fontWeight: FontWeight.bold),
                ),
                Text(
                  // ✅ تم استخدام مفاتيح الترجمة للحالة
                  (imageFile != null || imageUrl != null)
                      ? "attached"
                            .tr // "مرفق"
                      : "not_attached".tr, // "غير مرفق"
                  style: TextStyle(
                    color: (imageFile != null || imageUrl != null)
                        ? Colors.green
                        : Colors.grey,
                    fontSize: 12,
                  ),
                ),
              ],
            ),
          ),
          const Icon(Icons.visibility, color: AppColors.primary),
        ],
      ),
    );
  }

  Widget _buildImage() {
    if (imageFile != null) {
      if (kIsWeb) {
        return Image.network(imageFile.path, fit: BoxFit.cover);
      } else {
        return Image.file(File(imageFile.path), fit: BoxFit.cover);
      }
    } else if (imageUrl != null) {
      return Image.network(
        imageUrl!,
        fit: BoxFit.cover,
        errorBuilder: (c, e, s) =>
            const Icon(Icons.broken_image, color: Colors.grey),
      );
    } else {
      return const Icon(Icons.description, color: Colors.grey);
    }
  }
}
