import 'dart:async';
import 'dart:convert';

import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:http/http.dart' as http;

import '../../../../core/constants/api_constants.dart';
import '../../../../data/models/apartment_model.dart';

class HomeController extends GetxController {

  final searchController = TextEditingController();
  final scrollController = ScrollController();

  var isScrolled = false.obs;
  var selectedCategoryIndex = 0.obs;
  var isLoading = false.obs;
  var currentIndex = 0.obs;

  var apartments = <ApartmentModel>[].obs;
  var filteredApartments = <ApartmentModel>[].obs;
  var featuredApartments = <ApartmentModel>[].obs;

  var currentGovernorate = 'الكل'.obs;
  var currentCity = 'الكل'.obs;
  var currentPriceRange = const RangeValues(0, 100000000).obs;
  var currentRooms = 1.obs;
  var selectedFacilities = <String>[].obs;

  final RxString _searchQuery = ''.obs;
  Worker? _debounceWorker;


  final categories = [
    'all',
    'villas',
    'hotel_apartments',
    'penthouse',
    'chalets',
    'farms',
  ];

  final List<String> allFacilities = [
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

    if (Get.arguments != null && Get.arguments is int) {
      currentIndex.value = Get.arguments;
    }

    _setupScrollListener();
    _setupSearchLogic();
    fetchApartments();
  }

  void _setupSearchLogic() {
    searchController.addListener(() {
      _searchQuery.value = searchController.text;
    });

    _debounceWorker = debounce(_searchQuery, (String query) {
      if (kDebugMode) print("🔍 Debounce Searching for: $query");
      fetchApartments(query: query);
    }, time: const Duration(milliseconds: 1000));
  }

  void _setupScrollListener() {
    scrollController.addListener(() {
      if (!scrollController.hasClients) return;
      if (scrollController.offset > 50) {
        if (!isScrolled.value) isScrolled.value = true;
      } else {
        if (isScrolled.value) isScrolled.value = false;
      }
    });
  }

  void changeTab(int index) {
    currentIndex.value = index;
  }


  Future<void> fetchAllApartments() async {
    resetFilters();
  }

  Future<void> fetchApartments({String? query}) async {
    isLoading.value = true;

    Map<String, String> queryParams = {};

    if (query != null && query.isNotEmpty) {
      queryParams['search'] = query;
    } else if (searchController.text.isNotEmpty) {
      queryParams['search'] = searchController.text;
    }

    if (currentGovernorate.value != 'الكل' &&
        currentGovernorate.value != 'all') {
      queryParams['governorate'] = currentGovernorate.value;
    }
    if (currentCity.value != 'الكل' && currentCity.value != 'all') {
      queryParams['city'] = currentCity.value;
    }

    if (currentPriceRange.value.start > 0) {
      queryParams['min_price'] = currentPriceRange.value.start.toString();
    }
    if (currentPriceRange.value.end < 100000000) {
      queryParams['max_price'] = currentPriceRange.value.end.toString();
    }
    if (currentRooms.value > 1) {
      queryParams['rooms'] = currentRooms.value.toString();
    }

    if (selectedFacilities.isNotEmpty) {
      queryParams['facilities'] = selectedFacilities.join(',');
    }

    if (selectedCategoryIndex.value != 0) {
      queryParams['type'] = categories[selectedCategoryIndex.value];
    }

    Uri url = Uri.parse(
      ApiConstants.searchApartments,
    ).replace(queryParameters: queryParams);

    try {
      if (kDebugMode) print("🚀 Requesting: $url");

      final response = await http.get(
        url,
        headers: {'Accept': 'application/json'},
      );

      if (response.statusCode == 200) {
        final data = jsonDecode(response.body);

        if (data['data'] != null) {
          List<dynamic> list = data['data'];

          var parsedList = list.map((e) => ApartmentModel.fromJson(e)).toList();

          apartments.assignAll(parsedList);
          filteredApartments.assignAll(parsedList);

          featuredApartments.assignAll(parsedList.take(5).toList());
        } else {
          _clearData();
        }
      } else {
        _clearData();
      }
    } catch (e) {
      if (kDebugMode) print("Error: $e");
      Get.snackbar("error".tr, "conn_error".tr);
    } finally {
      isLoading.value = false;
    }
  }

  void _clearData() {
    filteredApartments.clear();
    apartments.clear();
  }


  void changeCategory(int index) {
    selectedCategoryIndex.value = index;
    fetchApartments(query: searchController.text);
  }

  void applyFilters() {
    if (Get.isBottomSheetOpen ?? false) Get.back();
    fetchApartments(query: searchController.text);
  }

  void resetFilters() {
    currentGovernorate.value = 'الكل';
    currentCity.value = 'الكل';
    currentPriceRange.value = const RangeValues(0, 100000000);
    currentRooms.value = 1;
    selectedFacilities.clear();
    searchController.clear();
    _searchQuery.value = '';
    selectedCategoryIndex.value = 0;

    if (Get.isBottomSheetOpen ?? false) Get.back();
    fetchApartments();
  }

  void updateCityList(String governorate) {
    currentGovernorate.value = governorate;
    currentCity.value = 'الكل';
  }

  void filterApartments(String val) {
  }

  @override
  void onClose() {
    _debounceWorker?.dispose();
    searchController.dispose();
    scrollController.dispose();
    super.onClose();
  }
}
