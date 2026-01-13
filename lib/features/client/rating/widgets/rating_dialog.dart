import 'package:flutter/material.dart';
import 'package:get/get.dart';

import '../../../../shared/widgets/premium_button.dart';
import '../controllers/rating_controller.dart';

class RatingDialog extends StatefulWidget {
  final int bookingId; // ✅ استقبال رقم الحجز

  const RatingDialog({super.key, required this.bookingId});

  @override
  State<RatingDialog> createState() => _RatingDialogState();
}

class _RatingDialogState extends State<RatingDialog> {
  // استخدام الكنترولر (بحث عنه أو إنشاؤه)
  final controller = Get.isRegistered<RatingController>()
      ? Get.find<RatingController>()
      : Get.put(RatingController());

  final commentController = TextEditingController();
  double _currentRating = 0;

  @override
  void dispose() {
    commentController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    // الحصول على أبعاد الشاشة للتجاوب
    double screenWidth = MediaQuery.of(context).size.width;

    return Dialog(
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
      insetPadding: const EdgeInsets.symmetric(horizontal: 20, vertical: 24),
      child: Container(
        // تحديد عرض مناسب للجوال والتابلت
        width: screenWidth > 600 ? 500 : screenWidth * 0.9,
        padding: const EdgeInsets.all(20),
        child: SingleChildScrollView(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              // أيقونة وزينة
              const Icon(Icons.stars_rounded, color: Colors.amber, size: 60),
              const SizedBox(height: 15),

              Text(
                "how_was_stay".tr, // "كيف كانت إقامتك؟"
                style: const TextStyle(
                  fontSize: 20,
                  fontWeight: FontWeight.bold,
                ),
                textAlign: TextAlign.center,
              ),
              const SizedBox(height: 8),
              Text(
                "rating_hint".tr, // "رأيك يهمنا..."
                style: const TextStyle(color: Colors.grey, fontSize: 14),
                textAlign: TextAlign.center,
              ),
              const SizedBox(height: 25),

              // ⭐ نجوم التقييم (Responsive)
              FittedBox(
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: List.generate(5, (index) {
                    return IconButton(
                      padding: const EdgeInsets.symmetric(horizontal: 4),
                      constraints:
                          const BoxConstraints(), // إزالة القيود الافتراضية
                      onPressed: () {
                        setState(() {
                          _currentRating = index + 1.0;
                        });
                      },
                      icon: Icon(
                        index < _currentRating
                            ? Icons.star_rounded
                            : Icons.star_outline_rounded,
                        color: Colors.amber,
                        size: screenWidth > 600
                            ? 50
                            : 40, // حجم أكبر للشاشات الكبيرة
                      ),
                    );
                  }),
                ),
              ),
              const SizedBox(height: 25),

              // 📝 حقل التعليق
              Container(
                decoration: BoxDecoration(
                  color: Colors.grey[100],
                  borderRadius: BorderRadius.circular(15),
                ),
                child: TextField(
                  controller: commentController,
                  style: const TextStyle(fontSize: 14),
                  decoration: InputDecoration(
                    hintText: "comment_hint".tr, // "اكتب تعليقك هنا..."
                    hintStyle: const TextStyle(
                      fontSize: 13,
                      color: Colors.grey,
                    ),
                    border: InputBorder.none,
                    contentPadding: const EdgeInsets.all(15),
                  ),
                  maxLines: 4,
                ),
              ),
              const SizedBox(height: 30),

              // أزرار التحكم
              Obx(
                () => Column(
                  children: [
                    SizedBox(
                      width: double.infinity,
                      child: PremiumButton(
                        text: "submit_rating".tr, // "إرسال التقييم"
                        isLoading: controller.isLoading.value,
                        onPressed: () {
                          // استدعاء الدالة مع bookingId
                          controller.submitRating(
                            bookingId: widget.bookingId, // ✅ إرسال رقم الحجز
                            rating: _currentRating,
                            comment: commentController.text,
                          );
                        },
                      ),
                    ),
                    const SizedBox(height: 10),
                    // زر الإلغاء
                    TextButton(
                      onPressed: () => Get.back(),
                      child: Text(
                        "cancel".tr,
                        style: const TextStyle(color: Colors.grey),
                      ),
                    ),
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
