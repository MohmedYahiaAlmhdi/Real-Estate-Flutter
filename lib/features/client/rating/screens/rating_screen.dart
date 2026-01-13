import 'package:flutter/material.dart';
import 'package:get/get.dart';

import '../../../../shared/widgets/neu_card.dart';
import '../../../../shared/widgets/premium_button.dart';
import '../controllers/rating_controller.dart';

class RatingScreen extends StatefulWidget {
  // ✅ التعديل الجوهري: نستقبل رقم الحجز لربط التقييم به
  final int bookingId;

  const RatingScreen({super.key, required this.bookingId});

  @override
  State<RatingScreen> createState() => _RatingScreenState();
}

class _RatingScreenState extends State<RatingScreen> {
  // البحث عن الكنترولر أو إنشاؤه
  final RatingController controller = Get.put(RatingController());

  double _rating = 0;
  final _commentController = TextEditingController();

  @override
  void dispose() {
    _commentController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    // 1. Scaffold الأساسي
    return Scaffold(
      appBar: AppBar(
        title: Text("rating_title".tr), // "تقييم الإقامة"
        centerTitle: true,
      ),

      // 2. دعم السحب للتحديث (Pull-to-Refresh)
      body: RefreshIndicator(
        onRefresh: () => controller.refreshRatingData(),

        // 3. LayoutBuilder لجعل الواجهة متجاوبة مع كل الأحجام
        child: LayoutBuilder(
          builder: (context, constraints) {
            return SingleChildScrollView(
              // AlwaysScrollableScrollPhysics ضروري لعمل الـ Refresh حتى لو المحتوى قصير
              physics: const AlwaysScrollableScrollPhysics(),
              padding: const EdgeInsets.all(24),

              // ConstrainedBox لضمان أن العمود يملأ الشاشة عمودياً
              child: ConstrainedBox(
                constraints: BoxConstraints(
                  minHeight:
                      constraints.maxHeight - 48, // طرح الحواف العلوية والسفلية
                ),
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    // الأيقونة العلوية
                    const Icon(
                      Icons.rate_review_outlined,
                      size: 80,
                      color: Colors.grey,
                    ),
                    const SizedBox(height: 20),

                    // السؤال (مترجم ومتجاوب الحجم)
                    Text(
                      "how_was_stay".tr, // "كيف كانت إقامتك؟"
                      style: TextStyle(
                        fontSize: constraints.maxWidth > 600
                            ? 28
                            : 22, // تكبير الخط للتابلت
                        fontWeight: FontWeight.bold,
                      ),
                      textAlign: TextAlign.center,
                    ),
                    const SizedBox(height: 10),

                    // التلميح (مترجم)
                    Text(
                      "rating_hint".tr, // "رأيك يهمنا..."
                      style: const TextStyle(color: Colors.grey),
                      textAlign: TextAlign.center,
                    ),
                    const SizedBox(height: 40),

                    // ⭐ نجوم التقييم (متجاوبة داخل FittedBox لمنع الخطأ في الشاشات الصغيرة)
                    FittedBox(
                      child: Row(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: List.generate(5, (index) {
                          return IconButton(
                            // تكبير الأيقونات للتابلت
                            iconSize: constraints.maxWidth > 600 ? 50 : 40,
                            padding: const EdgeInsets.symmetric(horizontal: 4),
                            icon: Icon(
                              index < _rating
                                  ? Icons.star_rounded
                                  : Icons.star_outline_rounded,
                              color: Colors.amber,
                            ),
                            onPressed: () =>
                                setState(() => _rating = index + 1.0),
                          );
                        }),
                      ),
                    ),

                    const SizedBox(height: 40),

                    // 📝 حقل التعليق (NeuCard)
                    NeuCard(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 15,
                        vertical: 5,
                      ),
                      child: TextField(
                        controller: _commentController,
                        // زيادة عدد الأسطر للشاشات الكبيرة
                        maxLines: constraints.maxWidth > 600 ? 8 : 5,
                        decoration: InputDecoration(
                          hintText: "comment_hint".tr, // "اكتب تعليقك هنا..."
                          border: InputBorder.none,
                        ),
                      ),
                    ),

                    const SizedBox(height: 40),

                    // 🚀 زر الإرسال (مربوط بـ isLoading)
                    Obx(
                      () => SizedBox(
                        width: double.infinity,
                        child: PremiumButton(
                          text: "submit_rating".tr, // "إرسال التقييم"
                          isLoading: controller.isLoading.value,
                          onPressed: () {
                            // ✅ استدعاء دالة الإرسال في الكنترولر مع bookingId
                            controller.submitRating(
                              bookingId: widget.bookingId, // إرسال رقم الحجز
                              rating: _rating,
                              comment: _commentController.text,
                            );
                          },
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            );
          },
        ),
      ),
    );
  }
}
