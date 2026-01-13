import 'dart:convert';

import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:get_storage/get_storage.dart';
import 'package:http/http.dart' as http;
import 'package:intl/intl.dart';
import 'package:uni_pro_real_estate/features/client/bookings_history/screens/modify_booking_screen.dart';

import '../../../../core/constants/api_constants.dart';
import '../../../../data/models/booking_model.dart';

class MyBookingsController extends GetxController {
  var currentBookings = <BookingModel>[].obs;
  var pastBookings = <BookingModel>[].obs;
  var cancelledBookings = <BookingModel>[].obs;

  var isLoading = false.obs;
  final _box = GetStorage();

  @override
  void onInit() {
    super.onInit();
    fetchMyBookings();
  }

  Future<void> fetchMyBookings() async {
    isLoading.value = true;
    final token = _box.read('token');

    try {
      final response = await http.get(
        Uri.parse(ApiConstants.myBookings),
        headers: {
          'Accept': 'application/json',
          'Authorization': 'Bearer $token',
        },
      );

      if (response.statusCode == 200) {
        final data = jsonDecode(response.body);

        List<dynamic> list = [];
        if (data['data'] != null) {
          list = data['data'];
        } else if (data['bookings'] != null) {
          list = data['bookings'];
        }

        var parsedList = list.map((e) => BookingModel.fromJson(e)).toList();
        _categorizeBookings(parsedList);
      }
    } catch (e) {
      if (kDebugMode) print("Error fetching bookings: $e");
    } finally {
      isLoading.value = false;
    }
  }

  void _categorizeBookings(List<BookingModel> all) {
    currentBookings.clear();
    pastBookings.clear();
    cancelledBookings.clear();

    final now = DateTime.now();

    for (var booking in all) {
      if (booking.status == 'cancelled' || booking.status == 'rejected') {
        cancelledBookings.add(booking);
        continue;
      }

      DateTime? end = DateTime.tryParse(booking.endDate);
      if (end != null && end.isBefore(now.subtract(const Duration(days: 1)))) {
        pastBookings.add(booking);
      } else {
        currentBookings.add(booking);
      }
    }
  }

  void cancelBooking(int id) {
    Get.defaultDialog(
      title: "تأكيد الإلغاء",
      middleText: "هل أنت متأكد من رغبتك في إلغاء هذا الحجز؟",
      textConfirm: "نعم, إلغاء",
      textCancel: "تراجع",
      confirmTextColor: Colors.white,
      buttonColor: Colors.red,
      onConfirm: () async {
        Get.back();
        await _performCancel(id);
      },
    );
  }

  Future<void> _performCancel(int id) async {
    isLoading.value = true;
    final token = _box.read('token');

    try {
      final response = await http.delete(
        Uri.parse(ApiConstants.cancelBooking(id)),
        headers: {
          'Accept': 'application/json',
          'Authorization': 'Bearer $token',
        },
      );

      if (response.statusCode == 200) {
        Get.snackbar(
          "تم",
          "تم إلغاء الحجز بنجاح",
          backgroundColor: Colors.green,
          colorText: Colors.white,
        );
        fetchMyBookings();
      } else {
        final data = jsonDecode(response.body);
        Get.snackbar(
          "خطأ",
          data['message'] ?? "فشل الإلغاء",
          backgroundColor: Colors.red,
        );
      }
    } catch (e) {
      Get.snackbar("خطأ", "فشل الاتصال", backgroundColor: Colors.red);
    } finally {
      isLoading.value = false;
    }
  }

  void modifyBooking(int id) {
    try {
      var booking = currentBookings.firstWhere((b) => b.id == id);
      Get.to(() => const ModifyBookingScreen(), arguments: booking);
    } catch (e) {
      Get.snackbar("خطأ", "لم يتم العثور على الحجز");
    }
  }

  Future<void> updateBookingDate(int id, DateTimeRange newRange) async {
    final token = _box.read('token');
    final dateFormat = DateFormat('yyyy-MM-dd');

    try {
      final response = await http.put(
        Uri.parse(ApiConstants.updateBooking(id)),
        headers: {
          'Accept': 'application/json',
          'Content-Type': 'application/json',
          'Authorization': 'Bearer $token',
        },
        body: jsonEncode({
          'start_date': dateFormat.format(newRange.start),
          'end_date': dateFormat.format(newRange.end),
        }),
      );

      if (response.statusCode == 200) {
        Get.back();
        Get.snackbar(
          "نجاح",
          "تم تعديل التاريخ بنجاح",
          backgroundColor: Colors.green,
          colorText: Colors.white,
        );
        fetchMyBookings();
      } else {
        final data = jsonDecode(response.body);
        Get.snackbar(
          "تنبيه",
          data['message'] ?? "التاريخ غير متاح",
          backgroundColor: Colors.red,
        );
      }
    } catch (e) {
      Get.snackbar("خطأ", "فشل الاتصال", backgroundColor: Colors.red);
    }
  }
}
