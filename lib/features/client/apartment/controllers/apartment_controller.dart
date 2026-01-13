import 'dart:convert';

import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:get_storage/get_storage.dart';
import 'package:http/http.dart' as http;
import 'package:image_picker/image_picker.dart';

import '../../../../core/constants/api_constants.dart';
import '../../../../core/constants/syria_locations.dart';
import '../../../../data/models/apartment_model.dart';

class ApartmentController extends GetxController {
  late ApartmentModel apartment;
  var isFavorite = false.obs;
  var myApartments = <ApartmentModel>[].obs;
  var isLoading = false.obs;
  final _box = GetStorage();

  final titleController = TextEditingController();
  final priceController = TextEditingController();
  final descriptionController = TextEditingController();

  var roomsCount = 1.obs;
  var selectedGovernorate = 'دمشق'.obs;
  var selectedCity = 'المزة'.obs;
  var selectedFacilities = <String>[].obs;
  var selectedImages = <XFile>[].obs;

  var selectedType = 'apartment'.obs;

  final List<String> propertyTypes = [
    'apartment',
    'villas',
    'hotel_apartments',
    'penthouse',
    'chalets',
    'farms',
  ];
  final List<String> availableFacilities = [
    'wifi',
    'pool',
    'ac',
    'parking',
    'view',
    'elevator',
    'solar_energy',
  ];

  @override
  void onInit() {
    super.onInit();

    if (Get.arguments != null && Get.arguments is ApartmentModel) {
      apartment = Get.arguments;
      isFavorite.value = apartment.isFavorite;
    }

    String? role = _box.read('role');
    if (role == 'owner') {
      fetchMyProperties();
    }
  }


  void pickImages() async {
    final picker = ImagePicker();
    final pickedFiles = await picker.pickMultiImage();
    if (pickedFiles.isNotEmpty) {
      selectedImages.addAll(pickedFiles);
    }
  }

  void updateCity(String newCity) {
    selectedCity.value = newCity;
  }

  void updateGovernorate(String newGov) {
    selectedGovernorate.value = newGov;
    List<String> cities = SyriaLocations.getCities(newGov);
    if (cities.isNotEmpty) selectedCity.value = cities.first;
  }

  void toggleFacility(String facility) {
    if (selectedFacilities.contains(facility)) {
      selectedFacilities.remove(facility);
    } else {
      selectedFacilities.add(facility);
    }
  }


  Future<void> fetchMyProperties() async {
    try {
      isLoading.value = true;
      final token = _box.read('token');
      final response = await http.get(
        Uri.parse(ApiConstants.ownerProperties),
        headers: {
          'Authorization': 'Bearer $token',
          'Accept': 'application/json',
        },
      );

      if (response.statusCode == 200) {
        final data = jsonDecode(response.body);
        if (data['status'] == true) {
          myApartments.value = (data['data'] as List)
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

  Future<void> submitProperty() async {
    if (titleController.text.isEmpty ||
        priceController.text.isEmpty ||
        selectedImages.isEmpty) {
      Get.snackbar(
        "تنبيه",
        "يرجى ملء الحقول المطلوبة وإضافة صورة واحدة على الأقل",
      );
      return;
    }

    isLoading.value = true;
    final token = _box.read('token');

    try {
      var request = http.MultipartRequest(
        'POST',
        Uri.parse(ApiConstants.addApartment),
      );

      request.headers.addAll({
        'Authorization': 'Bearer $token',
        'Accept': 'application/json',
      });

      request.fields['title_ar'] = titleController.text;
      request.fields['title_en'] = titleController.text;
      request.fields['description_ar'] = descriptionController.text;
      request.fields['description_en'] = descriptionController.text;
      request.fields['price'] = priceController.text;

      request.fields['rooms_count'] = roomsCount.value.toString();
      request.fields['governorate'] = selectedGovernorate.value;
      request.fields['city'] = selectedCity.value;
      request.fields['type'] = selectedType.value;

      if (selectedFacilities.isNotEmpty) {
        request.fields['facilities'] = selectedFacilities.join(',');
      }

      if (selectedImages.isNotEmpty) {
        var file = selectedImages.first;
        if (kIsWeb) {
          var bytes = await file.readAsBytes();
          request.files.add(
            http.MultipartFile.fromBytes('image', bytes, filename: file.name),
          );
        } else {
          request.files.add(
            await http.MultipartFile.fromPath('image', file.path),
          );
        }
      }

      var streamedResponse = await request.send();
      var response = await http.Response.fromStream(streamedResponse);

      if (response.statusCode == 201 || response.statusCode == 200) {
        await fetchMyProperties();
        Get.back();
        Get.snackbar(
          "نجاح",
          "تمت إضافة العقار بنجاح وبانتظار الموافقة",
          backgroundColor: Colors.green,
          colorText: Colors.white,
        );
        _clearFields();
      } else {
        if (kDebugMode) print(response.body);
        Get.snackbar("فشل", "تأكد من البيانات", backgroundColor: Colors.red);
      }
    } catch (e) {
      Get.snackbar("خطأ", "فشل الاتصال: $e");
    } finally {
      isLoading.value = false;
    }
  }

  void _clearFields() {
    titleController.clear();
    priceController.clear();
    descriptionController.clear();
    selectedImages.clear();
    selectedFacilities.clear();
    roomsCount.value = 1;
  }

  Future<void> toggleFav() async {
    isFavorite.value = !isFavorite.value;
    final token = _box.read('token');
    if (token == null) {
      Get.snackbar("تنبيه", "يرجى تسجيل الدخول لإضافة المفضلة");
      isFavorite.value = !isFavorite.value;
      return;
    }

    try {
      final res = await http.post(
        Uri.parse(ApiConstants.toggleFavorite),
        headers: {
          'Authorization': 'Bearer $token',
          'Accept': 'application/json',
          'Content-Type': 'application/json',
        },
        body: jsonEncode({'apartment_id': apartment.id}),
      );

      if (res.statusCode == 200) {
        final data = jsonDecode(res.body);
        Get.snackbar(
          "المفضلة",
          data['message'],
          snackPosition: SnackPosition.BOTTOM,
          backgroundColor: Colors.black87,
          colorText: Colors.white,
          duration: const Duration(seconds: 1),
          margin: const EdgeInsets.all(10),
          borderRadius: 10,
        );
      } else {
        isFavorite.value = !isFavorite.value;
        Get.snackbar("خطأ", "فشل تحديث المفضلة");
      }
    } catch (e) {
      isFavorite.value = !isFavorite.value;
      if (kDebugMode) {
        print("Error toggling favorite: $e");
      }
    }
  }
}
