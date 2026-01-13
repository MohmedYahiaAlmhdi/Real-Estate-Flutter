import 'dart:convert';

import 'package:flutter/foundation.dart' show kIsWeb, kDebugMode;
import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:get_storage/get_storage.dart';
import 'package:http/http.dart' as http;
import 'package:image_picker/image_picker.dart';

import '../../../../core/constants/api_constants.dart';
import '../../../data/models/apartment_model.dart';
import '../../../data/models/booking_model.dart';
import '../../../data/models/user_model.dart';

class AdminController extends GetxController {
  final _box = GetStorage();
  final ImagePicker _picker = ImagePicker();

  var selectedIndex = 0.obs;
  var isLoading = false.obs;

  var pendingOwners = <UserModel>[].obs;
  var pendingRenters = <UserModel>[].obs;
  var allUsers = <UserModel>[].obs;

  var allApartments = <ApartmentModel>[].obs;
  var pendingApartments = <ApartmentModel>[].obs;

  var allBookings = <BookingModel>[].obs;

  var totalUsers = 0.obs;

  var profileImage = Rx<XFile?>(null);
  var currentProfileUrl = Rx<String?>(null);

  var currentUser = Rxn<UserModel>();

  late TextEditingController firstNameController;
  late TextEditingController lastNameController;
  late TextEditingController phoneController;

  @override
  void onInit() {
    super.onInit();
    _initializeProfileData();

    fetchAllPendingData();
    fetchAllUsers();
    fetchAllApartments();
    fetchPendingApartments();
    fetchAllBookings();
  }

  @override
  void onClose() {
    firstNameController.dispose();
    lastNameController.dispose();
    phoneController.dispose();
    super.onClose();
  }

  void _initializeProfileData() {
    var userData = _box.read('user_data');
    UserModel? userModel;
    if (userData != null) {
      userModel = UserModel.fromJson(userData);
      currentUser.value = userModel;
    }

    firstNameController = TextEditingController(
      text: userModel?.firstName ?? "",
    );
    lastNameController = TextEditingController(text: userModel?.lastName ?? "");
    phoneController = TextEditingController(text: userModel?.phone ?? "");

    if (userModel?.profilePhotoUrl != null) {
      currentProfileUrl.value =
          "${userModel!.profilePhotoUrl}?v=${DateTime.now().millisecondsSinceEpoch}";
    } else {
      currentProfileUrl.value = null;
    }
  }

  void changePage(int index) {
    selectedIndex.value = index;
    switch (index) {
      case 1:
        fetchAllUsers();
        break;
      case 2:
        fetchAllPendingData();
        break;
      case 3:
        fetchAllApartments();
        fetchPendingApartments();
        break;
      case 4:
        fetchAllBookings();
        break;
      case 5:
        _initializeProfileData();
        profileImage.value = null;
        break;
    }
  }

  Future<void> refreshProfile() async {
    try {
      final token = _box.read('token');
      final res = await http.get(
        Uri.parse(ApiConstants.user),
        headers: {
          'Authorization': 'Bearer $token',
          'Accept': 'application/json',
        },
      );

      if (res.statusCode == 200) {
        final data = jsonDecode(res.body);
        final userData = data['user'] ?? data;

        await _box.write('user_data', userData);

        currentUser.value = UserModel.fromJson(userData);

        firstNameController.text = currentUser.value?.firstName ?? "";
        lastNameController.text = currentUser.value?.lastName ?? "";
        phoneController.text = currentUser.value?.phone ?? "";

        if (currentUser.value?.profilePhotoUrl != null) {
          currentProfileUrl.value =
              "${currentUser.value!.profilePhotoUrl}?v=${DateTime.now().millisecondsSinceEpoch}";
        }
      }
    } catch (e) {
      if (kDebugMode) print("Refresh Error: $e");
    }
  }

  Future<void> fetchAllUsers() async {
    final token = _box.read('token');
    try {
      final res = await http.get(
        Uri.parse(ApiConstants.adminAllUsers),
        headers: {
          'Authorization': 'Bearer $token',
          'Accept': 'application/json',
        },
      );
      if (res.statusCode == 200) {
        final data = jsonDecode(res.body);
        if (data['status'] == true) {
          allUsers.value = (data['data'] as List)
              .map((e) => UserModel.fromJson(e))
              .toList();
        }
      }
    } catch (e) {
      if (kDebugMode) print(e);
    }
  }

  Future<void> fetchAllPendingData() async {
    final token = _box.read('token');
    final headers = {
      'Authorization': 'Bearer $token',
      'Accept': 'application/json',
    };
    try {
      final ownersRes = await http.get(
        Uri.parse(ApiConstants.adminPendingOwners),
        headers: headers,
      );
      if (ownersRes.statusCode == 200) {
        final data = jsonDecode(ownersRes.body);
        if (data['status'] == true) {
          pendingOwners.value = (data['data'] as List)
              .map((e) => UserModel.fromJson(e))
              .toList();
        }
      }
      final rentersRes = await http.get(
        Uri.parse(ApiConstants.adminPendingRenters),
        headers: headers,
      );
      if (rentersRes.statusCode == 200) {
        final data = jsonDecode(rentersRes.body);
        if (data['status'] == true) {
          pendingRenters.value = (data['data'] as List)
              .map((e) => UserModel.fromJson(e))
              .toList();
        }
      }
      totalUsers.value = pendingOwners.length + pendingRenters.length;
    } catch (e) {
      if (kDebugMode) print(e);
    }
  }

  Future<void> fetchAllApartments() async {
    final token = _box.read('token');
    try {
      final res = await http.get(
        Uri.parse(ApiConstants.adminAllApartments),
        headers: {
          'Authorization': 'Bearer $token',
          'Accept': 'application/json',
        },
      );
      if (res.statusCode == 200) {
        final data = jsonDecode(res.body);
        if (data['status'] == true) {
          allApartments.value = (data['data'] as List)
              .map((e) => ApartmentModel.fromJson(e))
              .toList();
        }
      }
    } catch (e) {
      if (kDebugMode) print(e);
    }
  }

  Future<void> fetchPendingApartments() async {
    final token = _box.read('token');
    try {
      final res = await http.get(
        Uri.parse(ApiConstants.adminPendingApartments),
        headers: {
          'Authorization': 'Bearer $token',
          'Accept': 'application/json',
        },
      );
      if (res.statusCode == 200) {
        final data = jsonDecode(res.body);
        if (data['status'] == true) {
          pendingApartments.value = (data['data'] as List)
              .map((e) => ApartmentModel.fromJson(e))
              .toList();
        }
      }
    } catch (e) {
      if (kDebugMode) print(e);
    }
  }

  Future<void> fetchAllBookings() async {
    final token = _box.read('token');
    try {
      final res = await http.get(
        Uri.parse(ApiConstants.adminAllBookings),
        headers: {
          'Authorization': 'Bearer $token',
          'Accept': 'application/json',
        },
      );
      if (res.statusCode == 200) {
        final data = jsonDecode(res.body);
        if (data['status'] == true) {
          allBookings.value = (data['data'] as List)
              .map((e) => BookingModel.fromJson(e))
              .toList();
        }
      }
    } catch (e) {
      if (kDebugMode) print(e);
    }
  }

  Future<void> approveUser(int id, String role) async {
    final url = role == 'owner'
        ? ApiConstants.approveOwner(id)
        : ApiConstants.approveRenter(id);
    await _performAction(url, "تم قبول المستخدم ✅", refreshUsers: true);
  }

  Future<void> rejectUser(int id, String role) async {
    final url = role == 'owner'
        ? ApiConstants.rejectOwner(id)
        : ApiConstants.rejectRenter(id);
    await _performAction(url, "تم رفض المستخدم ❌", refreshUsers: true);
  }

  Future<void> deleteUser(int id) async {
    isLoading.value = true;
    final token = _box.read('token');
    try {
      final url = ApiConstants.deleteUser(id);
      final res = await http.delete(
        Uri.parse(url),
        headers: {
          'Authorization': 'Bearer $token',
          'Accept': 'application/json',
        },
      );

      if (res.statusCode == 200) {
        Get.snackbar(
          "نجاح",
          "تم حذف المستخدم نهائياً",
          backgroundColor: Colors.green,
          colorText: Colors.white,
        );
        await fetchAllUsers();
        await fetchAllPendingData();
      } else {
        Get.snackbar(
          "خطأ",
          "فشل الحذف",
          backgroundColor: Colors.red,
          colorText: Colors.white,
        );
      }
    } catch (e) {
      Get.snackbar(
        "خطأ",
        "فشل الاتصال: $e",
        backgroundColor: Colors.red,
        colorText: Colors.white,
      );
    } finally {
      isLoading.value = false;
    }
  }

  Future<void> approveApartment(int id) async {
    final url = ApiConstants.adminApproveApartment(id);
    await _performAction(
      url,
      "تم اعتماد الشقة ونشرها ✅",
      refreshApartments: true,
    );
  }

  Future<void> rejectApartment(int id) async {
    final url = ApiConstants.adminRejectApartment(id);
    await _performAction(url, "تم رفض الشقة وحذفها ❌", refreshApartments: true);
  }

  Future<void> _performAction(
    String url,
    String msg, {
    bool refreshUsers = false,
    bool refreshApartments = false,
  }) async {
    isLoading.value = true;
    final token = _box.read('token');
    try {
      String method = 'PATCH';
      if (url.contains('reject') || url.contains('delete')) {
        method = 'DELETE';
      }
      if (url.contains('approve')) method = 'PATCH';

      final request = http.Request(method, Uri.parse(url));
      request.headers.addAll({
        'Authorization': 'Bearer $token',
        'Accept': 'application/json',
      });

      final streamedRes = await request.send();
      final res = await http.Response.fromStream(streamedRes);

      if (res.statusCode == 200) {
        Get.snackbar(
          "نجاح",
          msg,
          backgroundColor: Colors.green,
          colorText: Colors.white,
        );

        if (refreshUsers) {
          await fetchAllPendingData();
          await fetchAllUsers();
        }

        if (refreshApartments) {
          await fetchPendingApartments();
          await fetchAllApartments();
        }
      } else {
        final body = jsonDecode(res.body);
        Get.snackbar(
          "تنبيه",
          body['message'] ?? "حدث خطأ",
          backgroundColor: Colors.orange,
          colorText: Colors.white,
        );
      }
    } catch (e) {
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

  Future<void> pickImage() async {
    final XFile? image = await _picker.pickImage(source: ImageSource.gallery);
    if (image != null) profileImage.value = image;
  }

  Future<void> updateAdminProfile() async {
    try {
      isLoading.value = true;
      String? token = _box.read('token');
      var request = http.MultipartRequest(
        'POST',
        Uri.parse(ApiConstants.updateProfile),
      );
      request.headers.addAll({
        'Authorization': 'Bearer $token',
        'Accept': 'application/json',
      });

      request.fields['first_name'] = firstNameController.text;
      request.fields['last_name'] = lastNameController.text;
      request.fields['phone'] = phoneController.text;

      if (profileImage.value != null) {
        if (kIsWeb) {
          var bytes = await profileImage.value!.readAsBytes();
          request.files.add(
            http.MultipartFile.fromBytes(
              'profile_photo',
              bytes,
              filename: profileImage.value!.name,
            ),
          );
        } else {
          request.files.add(
            await http.MultipartFile.fromPath(
              'profile_photo',
              profileImage.value!.path,
            ),
          );
        }
      }

      var streamedResponse = await request.send();
      var response = await http.Response.fromStream(streamedResponse);
      var jsonResponse = jsonDecode(response.body);

      if (response.statusCode == 200 && jsonResponse['user'] != null) {
        await _box.write('user_data', jsonResponse['user']);

        UserModel updatedUser = UserModel.fromJson(jsonResponse['user']);

        currentUser.value = updatedUser;

        firstNameController.text = updatedUser.firstName ?? "";
        lastNameController.text = updatedUser.lastName ?? "";
        phoneController.text = updatedUser.phone ?? "";

        if (updatedUser.profilePhotoUrl != null) {
          currentProfileUrl.value =
              "${updatedUser.profilePhotoUrl}?v=${DateTime.now().millisecondsSinceEpoch}";
        } else {
          currentProfileUrl.value = null;
        }

        Get.snackbar(
          "نجاح",
          "تم التحديث",
          backgroundColor: Colors.green,
          colorText: Colors.white,
        );
        profileImage.value = null;
      } else {
        Get.snackbar(
          "خطأ",
          jsonResponse['message'] ?? "فشل التحديث",
          backgroundColor: Colors.red,
          colorText: Colors.white,
        );
      }
    } catch (e) {
      Get.snackbar(
        "خطأ",
        "فشل الاتصال",
        backgroundColor: Colors.red,
        colorText: Colors.white,
      );
    } finally {
      isLoading.value = false;
    }
  }
}
