import 'dart:convert';

import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:get_storage/get_storage.dart';
import 'package:http/http.dart' as http;

import '../../../../core/constants/api_constants.dart';
import '../../../../data/models/apartment_model.dart';

class MyPropertiesController extends GetxController {
  var myProperties = <ApartmentModel>[].obs;
  var isLoading = false.obs;
  final _box = GetStorage();

  @override
  void onInit() {
    super.onInit();
    fetchMyProperties();
  }

  Future<void> fetchMyProperties() async {
    if (myProperties.isEmpty) isLoading.value = true;

    final token = _box.read('token');

    try {
      final response = await http.get(
        Uri.parse(ApiConstants.ownerProperties),
        headers: {
          'Accept': 'application/json',
          'Authorization': 'Bearer $token',
        },
      );

      if (response.statusCode == 200) {
        final data = jsonDecode(response.body);
        if (data['status'] == true) {
          var list = data['data'] as List;
          myProperties.value = list
              .map((e) => ApartmentModel.fromJson(e))
              .toList();
        }
      }
    } catch (e) {
      if (kDebugMode) print("Error fetching properties: $e");
    } finally {
      isLoading.value = false;
    }
  }

  Future<void> deleteProperty(int id) async {
    final deletedItem = myProperties.firstWhere((p) => p.id == id);
    myProperties.removeWhere((p) => p.id == id);

    final token = _box.read('token');

    try {
      final response = await http.delete(
        Uri.parse(
          ApiConstants.deleteApartment(id),
        ),
        headers: {
          'Accept': 'application/json',
          'Authorization': 'Bearer $token',
        },
      );

      if (response.statusCode == 200) {
        Get.snackbar(
          "تم",
          "تم حذف العقار بنجاح",
          backgroundColor: Colors.green,
          colorText: Colors.white,
        );
      } else {
        myProperties.add(deletedItem);
        myProperties.sort((a, b) => b.id.compareTo(a.id));

        Get.snackbar(
          "خطأ",
          "فشل الحذف، حاول مرة أخرى",
          backgroundColor: Colors.red,
          colorText: Colors.white,
        );
      }
    } catch (e) {
      myProperties.add(deletedItem);
      myProperties.sort((a, b) => b.id.compareTo(a.id));

      Get.snackbar(
        "خطأ",
        "فشل الاتصال بالسيرفر",
        backgroundColor: Colors.red,
        colorText: Colors.white,
      );
    }
  }
}
