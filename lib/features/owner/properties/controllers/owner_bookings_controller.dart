import 'dart:convert';

import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:get_storage/get_storage.dart';
import 'package:http/http.dart' as http;

import '../../../../core/constants/api_constants.dart';
import '../../../../data/models/booking_model.dart';

class OwnerBookingsController extends GetxController {
  var bookings = <BookingModel>[].obs;

  var isLoading = false.obs;

  final _box = GetStorage();

  @override
  void onInit() {
    super.onInit();
    fetchOwnerBookings();
  }

  Future<void> fetchOwnerBookings() async {
    isLoading.value = true;
    final token = _box.read('token');

    try {
      final response = await http.get(
        Uri.parse(ApiConstants.ownerBookings),
        headers: {
          'Accept': 'application/json',
          'Authorization': 'Bearer $token',
        },
      );

      if (response.statusCode == 200) {
        final data = jsonDecode(response.body);

        var list = (data['data'] ?? []) as List;

        bookings.value = list.map((e) => BookingModel.fromJson(e)).toList();
      } else {
        if (kDebugMode) {
          print("Failed to load bookings: ${response.statusCode}");
        }
      }
    } catch (e) {
      if (kDebugMode) {
        print("Error fetching owner bookings: $e");
      }
    } finally {
      isLoading.value = false;
    }
  }

  void updateStatus(int bookingId, String newStatus) async {
    final token = _box.read('token');

    Get.showOverlay(
      asyncFunction: () async {
        try {
          final response = await http.put(
            Uri.parse(ApiConstants.updateBookingStatus(bookingId)),
            headers: {
              'Accept': 'application/json',
              'Content-Type': 'application/json',
              'Authorization': 'Bearer $token',
            },
            body: jsonEncode({'status': newStatus}),
          );

          if (response.statusCode == 200) {
            Get.snackbar(
              "success".tr,
              newStatus == 'confirmed'
                  ? "msg_booking_accepted"
                        .tr
                  : "msg_booking_rejected".tr,
              backgroundColor: newStatus == 'confirmed'
                  ? Colors.green
                  : Colors.red,
              colorText: Colors.white,
              snackPosition: SnackPosition.BOTTOM,
              margin: const EdgeInsets.all(10),
              duration: const Duration(seconds: 3),
            );

            fetchOwnerBookings();
          } else {
            final body = jsonDecode(response.body);
            Get.snackbar(
              "alert".tr,
              body['message'] ?? "op_failed".tr,
              backgroundColor: Colors.red,
              colorText: Colors.white,
            );
          }
        } catch (e) {
          Get.snackbar(
            "error".tr,
            "conn_error".tr,
            backgroundColor: Colors.red,
            colorText: Colors.white,
          );
        }
      },
      loadingWidget: const Center(
        child: CircularProgressIndicator(
          valueColor: AlwaysStoppedAnimation<Color>(Colors.white),
        ),
      ),
    );
  }
}
