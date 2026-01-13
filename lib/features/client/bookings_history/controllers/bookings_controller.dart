import 'dart:convert';

import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:get_storage/get_storage.dart';
import 'package:http/http.dart' as http;
import 'package:intl/intl.dart';

import '../../../../core/constants/api_constants.dart';
import '../../../../data/models/booking_model.dart';
import '../screens/modify_booking_screen.dart';

class BookingsController extends GetxController {
  var currentBookings = <BookingModel>[].obs;
  var pastBookings = <BookingModel>[].obs;
  var cancelledBookings = <BookingModel>[].obs;

  var isLoading = false.obs;
  final _box = GetStorage();

  @override
  void onInit() {
    super.onInit();
    fetchBookings();
  }

  Future<void> fetchBookings() async {
    if (currentBookings.isEmpty &&
        pastBookings.isEmpty &&
        cancelledBookings.isEmpty) {
      isLoading.value = true;
    }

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

        var listData = data['data'] ?? data['bookings'];

        if (listData != null) {
          var list = (listData as List)
              .map((e) => BookingModel.fromJson(e))
              .toList();

          _categorizeBookings(list);
        }
      } else {
        if (kDebugMode) {
          print("Failed to load bookings: ${response.statusCode}");
        }
      }
    } catch (e) {
      if (kDebugMode) {
        print("Error fetching bookings: $e");
      }
      Get.snackbar("error".tr, "conn_error".tr);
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
      } else if (booking.status == 'completed') {
        pastBookings.add(booking);
      } else {
        final end = DateTime.tryParse(booking.endDate) ?? now;
        if (end.isBefore(now)) {
          pastBookings.add(booking);
        } else {
          currentBookings.add(booking);
        }
      }
    }
  }

  void cancelBooking(int id) {
    Get.defaultDialog(
      title: "cancel_booking_title".tr,
      middleText: "cancel_booking_msg"
          .tr,
      textConfirm: "yes_cancel".tr,
      textCancel: "cancel".tr,
      confirmTextColor: Colors.white,
      buttonColor: Colors.red,
      cancelTextColor: Colors.black,
      onConfirm: () async {
        Get.back();
        await _performCancel(id);
      },
    );
  }

  Future<void> _performCancel(int id) async {
    Get.showOverlay(
      asyncFunction: () async {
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
              "success".tr,
              "booking_cancelled".tr,
              backgroundColor: Colors.green,
              colorText: Colors.white,
            );
            await fetchBookings();
          } else {
            final data = jsonDecode(response.body);
            Get.snackbar(
              "error".tr,
              data['message'] ?? "error_occured".tr,
              backgroundColor: Colors.red,
              colorText: Colors.white,
            );
          }
        } catch (e) {
          Get.snackbar("error".tr, "conn_error".tr);
        }
      },
      loadingWidget: const Center(
        child: CircularProgressIndicator(color: Colors.white),
      ),
    );
  }

  void modifyBooking(int id) {
    var booking = currentBookings.firstWhere((b) => b.id == id);
    Get.to(() => const ModifyBookingScreen(), arguments: booking);
  }

  Future<void> updateBookingDate(int id, DateTimeRange newRange) async {
    final token = _box.read('token');
    final dateFormat = DateFormat('yyyy-MM-dd');

    isLoading.value = true;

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
          "success".tr,
          "booking_updated".tr,
          backgroundColor: Colors.green,
          colorText: Colors.white,
        );

        await fetchBookings();
      } else {
        final data = jsonDecode(response.body);
        Get.snackbar(
          "alert".tr,
          data['message'] ?? "date_unavailable".tr,
          backgroundColor: Colors.red,
          colorText: Colors.white,
        );
      }
    } catch (e) {
      Get.snackbar("error".tr, "conn_error".tr);
    } finally {
      isLoading.value = false;
    }
  }
}
