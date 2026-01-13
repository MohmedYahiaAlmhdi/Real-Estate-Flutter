import 'dart:convert';

import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:get_storage/get_storage.dart';
import 'package:http/http.dart' as http;

import '../../../../core/constants/api_constants.dart';
import '../../../../data/models/apartment_model.dart';

class FavoritesController extends GetxController {
  var favoriteApartments = <ApartmentModel>[].obs;
  var isLoading = false.obs;
  final _box = GetStorage();

  @override
  void onInit() {
    super.onInit();
    fetchFavorites();
  }

  Future<void> fetchFavorites() async {
    final token = _box.read('token');
    if (token == null) return;

    try {
      final response = await http.get(
        Uri.parse(ApiConstants.getFavorites),
        headers: {
          'Accept': 'application/json',
          'Authorization': 'Bearer $token',
        },
      );

      if (response.statusCode == 200) {
        final data = jsonDecode(response.body);
        if (data['status'] == true && data['data'] != null) {
          var list = data['data'] as List;
          favoriteApartments.assignAll(
            list.map((e) => ApartmentModel.fromJson(e)).toList(),
          );
        }
      }
    } catch (e) {
      if (kDebugMode) {
        print("Error fetching favorites: $e");
      }
    }
  }

  bool isFavorite(int apartmentId) {
    return favoriteApartments.any((element) => element.id == apartmentId);
  }

  Future<void> toggleFavorite(ApartmentModel apartment) async {
    final token = _box.read('token');

    bool currentlyFav = isFavorite(apartment.id);

    if (currentlyFav) {
      favoriteApartments.removeWhere((e) => e.id == apartment.id);
      Get.snackbar(
        "success".tr,
        "fav_removed".tr,
        duration: const Duration(seconds: 1),
      );
    } else {
      favoriteApartments.add(apartment);
      Get.snackbar(
        "success".tr,
        "fav_added".tr,
        backgroundColor: Colors.red.withValues(alpha: 0.8),
        colorText: Colors.white,
        duration: const Duration(seconds: 1),
      );
    }

    try {
      final response = await http.post(
        Uri.parse(ApiConstants.toggleFavorite),
        headers: {
          'Accept': 'application/json',
          'Content-Type': 'application/json',
          'Authorization': 'Bearer $token',
        },
        body: jsonEncode({'apartment_id': apartment.id}),
      );

      if (response.statusCode != 200) {
        if (currentlyFav) {
          favoriteApartments.add(apartment);
        } else {
          favoriteApartments.removeWhere((e) => e.id == apartment.id);
        }
        Get.snackbar("error".tr, "fav_error".tr);
      }
    } catch (e) {
      if (kDebugMode) {
        print(e);
      }
      if (currentlyFav) {
        favoriteApartments.add(apartment);
      } else {
        favoriteApartments.removeWhere((e) => e.id == apartment.id);
      }
    }
  }

  Future<void> removeFromFavorites(int apartmentId) async {
    final itemIndex = favoriteApartments.indexWhere((e) => e.id == apartmentId);
    if (itemIndex == -1) return;

    final item = favoriteApartments[itemIndex];

    favoriteApartments.removeAt(itemIndex);

    final token = _box.read('token');
    try {
      await http.post(
        Uri.parse(ApiConstants.toggleFavorite),
        headers: {
          'Accept': 'application/json',
          'Content-Type': 'application/json',
          'Authorization': 'Bearer $token',
        },
        body: jsonEncode({'apartment_id': apartmentId}),
      );
    } catch (e) {
      favoriteApartments.insert(itemIndex, item);
      Get.snackbar("error".tr, "fav_delete_error".tr);
    }
  }
}
