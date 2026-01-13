import 'dart:convert';

import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:get_storage/get_storage.dart';
import 'package:http/http.dart' as http;

import '../../../../core/constants/api_constants.dart';
import '../../../../core/constants/app_colors.dart';

class PaymentController extends GetxController {
  final _box = GetStorage();
  var isLoading = false.obs;

  final cardNumberController = TextEditingController();
  final expiryDateController = TextEditingController();
  final cvvController = TextEditingController();
  final holderNameController = TextEditingController();

  Future<void> makePayment(int bookingId) async {
    if (cardNumberController.text.length < 16 || cvvController.text.isEmpty) {
      Get.snackbar(
        "خطأ",
        "يرجى إدخال بيانات البطاقة بشكل صحيح",
        backgroundColor: Colors.red,
        colorText: Colors.white,
      );
      return;
    }

    isLoading.value = true;
    final token = _box.read('token');

    try {
      final response = await http.post(
        Uri.parse(ApiConstants.processPayment),
        headers: {
          'Authorization': 'Bearer $token',
          'Accept': 'application/json',
          'Content-Type': 'application/json',
        },
        body: jsonEncode({
          'booking_id': bookingId,
          'card_number': cardNumberController.text.replaceAll(
            ' ',
            '',
          ),
          'expiry_date': expiryDateController.text,
          'cvv': cvvController.text,
          'holder_name': holderNameController.text,
        }),
      );

      final json = jsonDecode(response.body);

      if (response.statusCode == 200 && json['status'] == true) {
        Get.defaultDialog(
          title: "تم بنجاح",
          middleText: "تم دفع المبلغ وتأكيد حجزك بنجاح! 🎉",
          textConfirm: "حسناً",
          confirmTextColor: Colors.white,
          buttonColor: AppColors.primary,
          onConfirm: () => Get.offAllNamed('/MainLayout'),
        );
      } else {
        Get.snackbar(
          "فشل الدفع",
          json['message'] ?? "تأكد من بيانات البطاقة",
          backgroundColor: Colors.red,
          colorText: Colors.white,
        );
      }
    } catch (e) {
      if (kDebugMode) {
        print(e);
      }
      Get.snackbar(
        "خطأ",
        "حدث خطأ في الاتصال",
        backgroundColor: Colors.red,
        colorText: Colors.white,
      );
    } finally {
      isLoading.value = false;
    }
  }
}
