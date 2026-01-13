import 'dart:convert';

import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:get_storage/get_storage.dart';
import 'package:http/http.dart' as http;
import 'package:intl/intl.dart';
import 'package:latlong2/latlong.dart';

import '../../../../core/constants/api_constants.dart';
import '../../../../core/constants/app_colors.dart';
import '../../../../data/models/apartment_model.dart';
import '../../booking/controllers/my_bookings_controller.dart';
import '../screens/checkout_screen.dart';
import '../screens/location_picker_screen.dart';

class BookingController extends GetxController {
  late ApartmentModel apartment;
  var selectedRange = Rxn<DateTimeRange>();

  var totalPrice = 0.0.obs;
  var tax = 0.0.obs;
  var finalPrice = 0.0.obs;
  var isProcessing = false.obs;

  final _box = GetStorage();
  final List<DateTimeRange> bookedRanges = [];

  var userLocation = Rxn<LatLng>();
  var addressText = "map_select_hint".tr.obs;

  final cardNumberCtrl = TextEditingController();
  final expiryDateCtrl = TextEditingController();
  final cvvCtrl = TextEditingController();
  final holderNameCtrl = TextEditingController();

  @override
  void onInit() {
    super.onInit();
    if (Get.arguments is ApartmentModel) {
      apartment = Get.arguments;
    }
    cardNumberCtrl.text = "4242424242424242";
    holderNameCtrl.text = "GUEST USER";
    expiryDateCtrl.text = "12/30";
    cvvCtrl.text = "123";
  }

  @override
  void onClose() {
    cardNumberCtrl.dispose();
    expiryDateCtrl.dispose();
    cvvCtrl.dispose();
    holderNameCtrl.dispose();
    super.onClose();
  }

  void selectDate(DateTimeRange? range) {
    if (range != null) {
      selectedRange.value = range;
      int days = range.end.difference(range.start).inDays;
      if (days == 0) days = 1;
      double subTotal = days * apartment.price;
      totalPrice.value = subTotal;
      tax.value = subTotal * 0.15;
      finalPrice.value = subTotal;
    }
  }

  bool isRangeAvailable(DateTimeRange range) => true;

  void proceedToCheckout() {
    if (selectedRange.value == null) {
      Get.snackbar(
        "alert".tr,
        "select_date_error".tr,
        backgroundColor: Colors.amber,
      );
      return;
    }
    Get.to(() => const CheckoutScreen());
  }

  void pickLocationOnMap() async {
    final result = await Get.to(() => const LocationPickerScreen());
    if (result != null && result is LatLng) {
      userLocation.value = result;
      addressText.value =
          "${'location_selected'.tr}: ${result.latitude.toStringAsFixed(4)}, ${result.longitude.toStringAsFixed(4)}";
    }
  }

  void processBookingAndPayment() async {
    if (cardNumberCtrl.text.isEmpty || cvvCtrl.text.isEmpty) {
      Get.snackbar(
        "error".tr,
        "enter_card_details".tr,
        backgroundColor: Colors.red,
        colorText: Colors.white,
      );
      return;
    }

    if (userLocation.value == null) {
      Get.snackbar(
        "location_required".tr,
        "select_location_error".tr,
        backgroundColor: Colors.amber,
        snackPosition: SnackPosition.TOP,
      );
      return;
    }

    isProcessing.value = true;
    final token = _box.read('token');
    final dateFormat = DateFormat('yyyy-MM-dd');
    final startDate = dateFormat.format(selectedRange.value!.start);
    final endDate = dateFormat.format(selectedRange.value!.end);

    try {
      final bookingRes = await http.post(
        Uri.parse(ApiConstants.createBooking),
        headers: {
          'Accept': 'application/json',
          'Content-Type': 'application/json',
          'Authorization': 'Bearer $token',
        },
        body: jsonEncode({
          'apartment_id': apartment.id,
          'start_date': startDate,
          'end_date': endDate,
          'user_location':
              "${userLocation.value!.latitude}, ${userLocation.value!.longitude}",
          'latitude': userLocation.value!.latitude,
          'longitude': userLocation.value!.longitude,
        }),
      );

      final bookingData = jsonDecode(bookingRes.body);

      if (bookingRes.statusCode == 201) {
        final int bookingId = bookingData['data']['id'];

        final paymentRes = await http.post(
          Uri.parse(ApiConstants.processPayment),
          headers: {
            'Accept': 'application/json',
            'Content-Type': 'application/json',
            'Authorization': 'Bearer $token',
          },
          body: jsonEncode({
            'booking_id': bookingId,
            'card_number': cardNumberCtrl.text.replaceAll(' ', ''),
            'expiry_date': expiryDateCtrl.text,
            'cvv': cvvCtrl.text,
            'holder_name': holderNameCtrl.text,
          }),
        );

        final paymentData = jsonDecode(paymentRes.body);

        if (paymentRes.statusCode == 200 && paymentData['status'] == true) {
          Get.defaultDialog(
            title: "booking_success_title".tr,
            middleText: "booking_payment_received".tr,
            textConfirm: "my_bookings".tr,
            confirmTextColor: Colors.white,
            buttonColor: AppColors.primary,
            barrierDismissible: false,
            onConfirm: () {
              Get.delete<BookingController>();

              if (Get.isRegistered<MyBookingsController>()) {
                Get.find<MyBookingsController>().fetchMyBookings();
              } else {
                Get.put(MyBookingsController()).fetchMyBookings();
              }

              Get.offAllNamed('/MainLayout', arguments: 2);
            },
          );
        } else {
          Get.snackbar(
            "alert".tr,
            paymentData['message'] ?? "payment_failed".tr,
            backgroundColor: Colors.orange,
          );
        }
      } else {
        Get.snackbar(
          "error".tr,
          bookingData['message'] ?? "booking_failed".tr,
          backgroundColor: Colors.red,
          colorText: Colors.white,
        );
      }
    } catch (e) {
      Get.snackbar(
        "error".tr,
        "${'connection_failed'.tr}: $e",
        backgroundColor: Colors.red,
        colorText: Colors.white,
      );
    } finally {
      isProcessing.value = false;
    }
  }
}
