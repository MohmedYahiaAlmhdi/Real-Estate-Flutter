import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:get_storage/get_storage.dart';
import 'package:http/http.dart' as http;
import 'package:image_picker/image_picker.dart';

import '../../../../core/constants/api_constants.dart';
import '../../../../core/constants/syria_locations.dart';

class AddPropertyController extends GetxController {

  final titleController = TextEditingController();
  final priceController = TextEditingController();
  final descriptionController = TextEditingController();

  var selectedGovernorate = 'دمشق'.obs;
  var selectedCity = 'المزة'.obs;

  var roomsCount = 1.obs;
  var selectedFacilities = <String>[].obs;

  var selectedImages = <XFile>[].obs;
  var isLoading = false.obs;
  final _box = GetStorage();

  final List<String> availableFacilities = [
    'wifi',
    'pool',
    'ac',
    'parking',
    'view',
    'elevator',
    'solar_energy',
  ];


  void updateCity(String newCity) {
    selectedCity.value = newCity;
  }

  void updateGovernorate(String newGov) {
    selectedGovernorate.value = newGov;

    List<String> cities = SyriaLocations.getCities(newGov);

    if (cities.isNotEmpty) {
      selectedCity.value = cities.first;
    } else {
      selectedCity.value = '';
    }
  }


  void pickImages() async {
    final picker = ImagePicker();
    final pickedFiles = await picker.pickMultiImage();
    if (pickedFiles.isNotEmpty) {
      selectedImages.addAll(pickedFiles);
    }
  }

  void toggleFacility(String facility) {
    if (selectedFacilities.contains(facility)) {
      selectedFacilities.remove(facility);
    } else {
      selectedFacilities.add(facility);
    }
  }


  void submitProperty() async {
    if (titleController.text.isEmpty ||
        priceController.text.isEmpty ||
        selectedCity.value.isEmpty ||
        selectedImages.isEmpty) {
      Get.snackbar(
        "alert".tr,
        "fill_all_fields_error".tr,
        backgroundColor: Colors.amber,
      );
      return;
    }

    isLoading.value = true;
    final token = _box.read('token');
    final uri = Uri.parse(ApiConstants.addApartment);

    try {
      var request = http.MultipartRequest('POST', uri);

      request.headers.addAll({
        'Accept': 'application/json',
        'Authorization': 'Bearer $token',
      });

      request.fields['title_ar'] = titleController.text;
      request.fields['title_en'] = titleController.text;
      request.fields['description_ar'] = descriptionController.text;
      request.fields['description_en'] = descriptionController.text;
      request.fields['price'] = priceController.text;

      request.fields['governorate'] = selectedGovernorate.value;
      request.fields['city'] = selectedCity.value;

      request.fields['rooms_count'] = roomsCount.value.toString();
      if (selectedFacilities.isNotEmpty) {
        request.fields['facilities'] = selectedFacilities.join(',');
      }

      if (selectedImages.isNotEmpty) {
        await _addFileToRequest(request, 'image', selectedImages.first);
      }

      if (kDebugMode) print("Submitting Property: ${request.fields}");

      var streamedResponse = await request.send();
      var response = await http.Response.fromStream(streamedResponse);

      if (response.statusCode == 201 || response.statusCode == 200) {
        Get.back();
        Get.snackbar(
          "success".tr,
          "property_added_success".tr,
          backgroundColor: Colors.green,
          colorText: Colors.white,
        );
      } else {
        if (kDebugMode) print("Server Error: ${response.body}");
        Get.snackbar("failed".tr, "check_data_error".tr);
      }
    } catch (e) {
      Get.snackbar("error".tr, "conn_error".tr);
      if (kDebugMode) print("Exception: $e");
    } finally {
      isLoading.value = false;
    }
  }

  Future<void> _addFileToRequest(
    http.MultipartRequest request,
    String fieldName,
    XFile file,
  ) async {
    if (kIsWeb) {
      var bytes = await file.readAsBytes();
      request.files.add(
        http.MultipartFile.fromBytes(fieldName, bytes, filename: file.name),
      );
    } else {
      request.files.add(
        await http.MultipartFile.fromPath(fieldName, file.path),
      );
    }
  }
}
