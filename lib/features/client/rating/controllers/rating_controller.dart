import 'dart:convert';

import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:get_storage/get_storage.dart';
import 'package:http/http.dart' as http;

import '../../../../core/constants/api_constants.dart';
import '../../bookings_history/controllers/bookings_controller.dart';
// ✅ استيراد الكنترولرات لتحديث البيانات تلقائياً
import '../../home/controllers/home_controller.dart';

class RatingController extends GetxController {
  // متغيرات الحالة
  var isLoading = false.obs;
  final _box = GetStorage();

  // 🔄 دالة التحديث اليدوي
  Future<void> refreshRatingData() async {
    // تحديث الصفحة الرئيسية (لإظهار النجوم الجديدة)
    if (Get.isRegistered<HomeController>()) {
      await Get.find<HomeController>().fetchApartments();
    }
    // تحديث قائمة الحجوزات (لإخفاء زر التقييم إذا لزم الأمر)
    if (Get.isRegistered<BookingsController>()) {
      await Get.find<BookingsController>().fetchBookings();
    }
  }

  // 🚀 دالة إرسال التقييم
  Future<void> submitRating({
    required int bookingId, // ✅ التعديل هنا: نستقبل رقم الحجز
    required double rating,
    String? comment,
  }) async {
    // 1. التحقق من صحة المدخلات
    if (rating == 0) {
      Get.snackbar(
        "alert".tr,
        "select_stars_error".tr,
        backgroundColor: Colors.amber,
        colorText: Colors.black,
      );
      return;
    }

    isLoading.value = true;
    final token = _box.read('token');

    try {
      // 2. إرسال الطلب للسيرفر
      final response = await http.post(
        Uri.parse(ApiConstants.addRating),
        headers: {
          'Accept': 'application/json',
          'Content-Type': 'application/json',
          'Authorization': 'Bearer $token',
        },
        body: jsonEncode({
          'booking_id': bookingId, // ✅ إرسال رقم الحجز للباك إند
          'rating': rating.toInt(),
          'comment': comment,
        }),
      );

      final data = jsonDecode(response.body);

      // 3. معالجة الاستجابة
      if (response.statusCode == 201 || response.statusCode == 200) {
        // 🔥 تحديث البيانات في الخلفية فوراً (Live Refresh)

        // أ) تحديث متوسط تقييم الشقق في الصفحة الرئيسية
        if (Get.isRegistered<HomeController>()) {
          Get.find<HomeController>().fetchApartments();
        }

        // ب) تحديث سجل الحجوزات (لمنع التقييم مرة أخرى)
        if (Get.isRegistered<BookingsController>()) {
          Get.find<BookingsController>().fetchBookings();
        }

        // إغلاق الديالوج
        Get.back();

        // إظهار رسالة نجاح
        Get.snackbar(
          "success".tr,
          "rating_success".tr,
          backgroundColor: Colors.green,
          colorText: Colors.white,
          snackPosition: SnackPosition.TOP,
        );
      } else {
        // في حال وجود خطأ (مثلاً: تم التقييم مسبقاً)
        Get.snackbar(
          "alert".tr,
          data['message'] ?? "error".tr,
          backgroundColor: Colors.red,
          colorText: Colors.white,
        );
      }
    } catch (e) {
      if (kDebugMode) {
        print("Error submitting rating: $e");
      }
      Get.snackbar(
        "error".tr,
        "conn_error".tr,
        backgroundColor: Colors.red,
        colorText: Colors.white,
      );
    } finally {
      isLoading.value = false;
    }
  }
}
