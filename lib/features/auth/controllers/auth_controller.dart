import 'dart:async';
import 'dart:convert';

import 'package:firebase_messaging/firebase_messaging.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:get_storage/get_storage.dart';
import 'package:http/http.dart' as http;
import 'package:image_picker/image_picker.dart';
import 'package:intl/intl.dart';
import 'package:zego_uikit_prebuilt_call/zego_uikit_prebuilt_call.dart';
import 'package:zego_uikit_signaling_plugin/zego_uikit_signaling_plugin.dart';

import '../../../../core/constants/api_constants.dart';
import '../../../data/models/user_model.dart';
import '../../client/home/screens/main_layout.dart';
import '../screens/auth_screen.dart';
import '../screens/otp_screen.dart';
import '../screens/register_info_screen.dart';
import '../screens/upload_docs_screen.dart';

class AuthController extends GetxController {
  final phoneController = TextEditingController();
  final passwordController = TextEditingController();
  final passwordConfirmController = TextEditingController();
  final firstNameController = TextEditingController();
  final lastNameController = TextEditingController();
  final dobController = TextEditingController();
  final emailController = TextEditingController();
  final otpController = TextEditingController();

  final isLoading = false.obs;
  final isLoginMode = true.obs;
  final RxString selectedRole = ''.obs;
  final user = Rxn<UserModel>();
  Timer? _statusTimer;

  final Rx<XFile?> profileImage = Rx<XFile?>(null);
  final Rx<XFile?> idFrontImage = Rx<XFile?>(null);
  final Rx<XFile?> idBackImage = Rx<XFile?>(null);

  final ImagePicker _picker = ImagePicker();
  final _box = GetStorage();

  @override
  void onInit() {
    super.onInit();
    fetchUserFromStorage();
    if (_box.read('token') != null) {
      _startStatusCheckTimer();
      if (user.value != null) {
        initZegoService(
          user.value!.id.toString(),
          "${user.value!.firstName} ${user.value!.lastName}",
        );
      }
    }
  }

  @override
  void onClose() {
    _statusTimer?.cancel();
    phoneController.dispose();
    passwordController.dispose();
    passwordConfirmController.dispose();
    firstNameController.dispose();
    lastNameController.dispose();
    dobController.dispose();
    emailController.dispose();
    otpController.dispose();
    super.onClose();
  }

  void initZegoService(String userId, String userName) {
    if (!kIsWeb) {
      ZegoUIKitPrebuiltCallInvitationService().init(
        appID: 217902822,
        appSign:
            '6f16dfe4030b98ccb51747b47deca7715b0982b7242c3b8eee0ddbefef6364af',
        userID: userId,
        userName: userName,
        plugins: [ZegoUIKitSignalingPlugin()],
      );
    }
  }

  void fetchUserFromStorage() {
    try {
      final u = _box.read('user_data');
      if (u != null) {
        user.value = UserModel.fromJson(u);
        selectedRole.value = user.value?.role ?? '';

        if (_box.read('role') == null) {
          _box.write('role', selectedRole.value);
        }
      }
    } catch (_) {
      user.value = null;
    }
  }

  void _startStatusCheckTimer() {
    _statusTimer?.cancel();
    _statusTimer = Timer.periodic(const Duration(seconds: 7), (timer) {
      if (Get.currentRoute == '/AuthScreen' && _box.read('token') != null) {
        _checkAccountStatusSilently();
      }
    });
  }

  Future<void> _checkAccountStatusSilently() async {
    try {
      final token = _box.read('token');
      if (token == null) return;

      final res = await http.get(
        Uri.parse(ApiConstants.updateProfile),
        headers: {
          'Authorization': 'Bearer $token',
          'Accept': 'application/json',
        },
      );

      if (res.statusCode == 200) {
        final data = jsonDecode(res.body);
        if (data['user'] != null && data['user']['status'] == 'approved') {
          _statusTimer?.cancel();
          await _box.write('user_data', data['user']);
          user.value = UserModel.fromJson(data['user']);

          initZegoService(
            user.value!.id.toString(),
            "${user.value!.firstName} ${user.value!.lastName}",
          );

          Get.offAll(() => const MainLayout());
        }
      }
    } catch (e) {
      debugPrint("Silent check error: $e");
    }
  }

  void setRole(String role) => selectedRole.value = role;

  Future<void> pickImage(String type) async {
    final XFile? image = await _picker.pickImage(source: ImageSource.gallery);
    if (image == null) return;
    if (type == 'profile') {
      profileImage.value = image;
    } else if (type == 'front') {
      idFrontImage.value = image;
    } else if (type == 'back') {
      idBackImage.value = image;
    }
  }

  Future<void> selectDate(BuildContext context) async {
    DateTime? picked = await showDatePicker(
      context: context,
      initialDate: DateTime(2000),
      firstDate: DateTime(1950),
      lastDate: DateTime.now(),
    );
    if (picked != null) {
      dobController.text = DateFormat('yyyy-MM-dd').format(picked);
    }
  }

  void toggleAuthMode(bool login) => isLoginMode.value = login;

  void submitAuth() {
    if (phoneController.text.isEmpty) {
      Get.snackbar("تنبيه", "يرجى إدخال رقم الهاتف");
      return;
    }
    if (isLoginMode.value) {
      if (passwordController.text.isEmpty) {
        Get.snackbar("تنبيه", "يرجى إدخال كلمة المرور");
        return;
      }
      login();
    } else {
      sendOtp();
    }
  }

  Future<void> login() async {
    isLoading.value = true;
    final url = Uri.parse(ApiConstants.login);

    try {
      final res = await http.post(
        url,
        headers: {
          'Content-Type': 'application/json',
          'Accept': 'application/json',
        },
        body: jsonEncode({
          'phone': phoneController.text.trim(),
          'password': passwordController.text,
        }),
      );

      final data = jsonDecode(res.body);

      if (res.statusCode == 200) {
        await _box.write('token', data['token']);
        await _box.write('user_data', data['user']);
        String role = data['user']['role'] ?? 'renter';
        await _box.write('role', role);

        user.value = UserModel.fromJson(data['user']);
        selectedRole.value = role;

        await sendFcmTokenToBackend();

        initZegoService(
          user.value!.id.toString(),
          "${user.value!.firstName} ${user.value!.lastName}",
        );

        if (role == 'admin') {
          Get.offAllNamed('/AdminDashboard');
        } else {
          Get.offAll(() => const MainLayout());
          Get.snackbar("مرحباً", "تم تسجيل الدخول بنجاح");
        }
      } else if (res.statusCode == 403) {
        if (data['token'] != null) {
          await _box.write('token', data['token']);
          await _box.write('user_data', data['user']);
          await sendFcmTokenToBackend();
          _startStatusCheckTimer();
        }
        Get.snackbar(
          "الحساب قيد المراجعة",
          "حسابك بانتظار موافقة الإدارة، سيتم تحويلك تلقائياً فور التفعيل",
          backgroundColor: Colors.orange,
          colorText: Colors.white,
        );
      } else {
        Get.snackbar(
          "فشل الدخول",
          data['message'] ?? "بيانات الدخول غير صحيحة",
          backgroundColor: Colors.red,
          colorText: Colors.white,
        );
      }
    } catch (e) {
      Get.snackbar("خطأ اتصال", "تأكد من اتصالك بالإنترنت");
    } finally {
      isLoading.value = false;
    }
  }

  Future<void> sendFcmTokenToBackend() async {
    try {
      FirebaseMessaging messaging = FirebaseMessaging.instance;
      String? fcmToken = await messaging.getToken();
      if (fcmToken == null) return;

      final token = _box.read('token');
      if (token == null) return;

      final response = await http.post(
        Uri.parse(ApiConstants.updateFcmToken),
        headers: {
          'Content-Type': 'application/json',
          'Accept': 'application/json',
          'Authorization': 'Bearer $token',
        },
        body: jsonEncode({'fcm_token': fcmToken}),
      );

      if (response.statusCode == 200) {
        debugPrint("✅ FCM Token updated on server");
      }
    } catch (e) {
      debugPrint("❌ Error sending FCM Token: $e");
    }
  }

  Future<void> sendOtp() async {
    if (emailController.text.isEmpty) {
      Get.snackbar("تنبيه", "يرجى إدخال البريد الإلكتروني لاستلام الكود");
      return;
    }

    isLoading.value = true;
    try {
      final response = await http.post(
        Uri.parse(ApiConstants.sendOtp),
        body: {
          'phone': phoneController.text.trim(),
          'email': emailController.text.trim(),
        },
      );

      if (response.statusCode == 200) {
        Get.to(() => const OTPScreen());
        Get.snackbar("نجاح", "تم إرسال الكود إلى بريدك الإلكتروني");
      } else {
        final data = jsonDecode(response.body);
        Get.snackbar("خطأ", data['message'] ?? "فشل إرسال الكود");
      }
    } catch (e) {
      Get.snackbar("خطأ", "فشل الاتصال بالسيرفر");
    } finally {
      isLoading.value = false;
    }
  }

  Future<void> verifyOtp(String otp) async {
    if (otp.length < 4) {
      Get.snackbar("تنبيه", "يرجى إدخال الكود كاملاً");
      return;
    }

    isLoading.value = true;
    try {
      final response = await http.post(
        Uri.parse(ApiConstants.verifyOtp),
        body: {'phone': phoneController.text.trim(), 'code': otp},
      );

      final data = jsonDecode(response.body);
      if (response.statusCode == 200 && data['status'] == true) {
        Get.to(() => const RegisterInfoScreen());
      } else {
        Get.snackbar("فشل التحقق", data['message'] ?? "الكود غير صحيح");
      }
    } catch (e) {
      Get.snackbar("خطأ", "فشل الاتصال بالسيرفر");
    } finally {
      isLoading.value = false;
    }
  }

  Future<void> resendOtp() async {
    try {
      await http.post(
        Uri.parse(ApiConstants.sendOtp),
        body: {
          'phone': phoneController.text.trim(),
          'email': emailController.text.trim(),
        },
      );
      Get.snackbar("نجاح", "تم إعادة إرسال الرمز الجديد");
    } catch (e) {
      Get.snackbar("خطأ", "تأكد من اتصالك بالإنترنت");
    }
  }

  Future<void> completeRegistration() async {
    if (profileImage.value == null ||
        idFrontImage.value == null ||
        idBackImage.value == null) {
      Get.snackbar("تنبيه", "جميع الصور مطلوبة");
      return;
    }

    isLoading.value = true;
    try {
      final request =
          http.MultipartRequest('POST', Uri.parse(ApiConstants.register))
            ..headers['Accept'] = 'application/json'
            ..fields.addAll({
              'first_name': firstNameController.text.trim(),
              'last_name': lastNameController.text.trim(),
              'phone': phoneController.text.trim(),
              'email': emailController.text.trim(),
              'password': passwordController.text,
              'password_confirmation': passwordConfirmController.text,
              'date_of_birth': dobController.text,
              'role': selectedRole.value,
            });

      await _addFileToRequest(request, 'profile_photo', profileImage.value!);
      await _addFileToRequest(request, 'id_photo', idFrontImage.value!);
      await _addFileToRequest(request, 'id_photo2', idBackImage.value!);

      final streamed = await request.send();
      final response = await http.Response.fromStream(streamed);
      final data = jsonDecode(response.body);

      if (response.statusCode == 201) {
        if (data['token'] != null) {
          await _box.write('token', data['token']);
          await _box.write('user_data', data['user']);
          await _box.write('role', data['user']['role']);
          user.value = UserModel.fromJson(data['user']);
          await sendFcmTokenToBackend();
        }

        Get.defaultDialog(
          title: "تم التسجيل بنجاح",
          middleText:
              "حسابك بانتظار الموافقة. سيتم تحويلك تلقائياً فور تفعيله.",
          barrierDismissible: false,
          onConfirm: () {
            clearAll();
            Get.offAll(() => const AuthScreen());
          },
        );
      } else {
        String msg = data['message'] ?? "حدث خطأ";
        if (data['errors'] != null) msg = data['errors'].values.first[0];
        Get.snackbar("فشل التسجيل", msg);
      }
    } catch (e) {
      Get.snackbar("خطأ", e.toString());
    } finally {
      isLoading.value = false;
    }
  }

  void savePersonalInfo() {
    if (selectedRole.value.isEmpty) {
      Get.snackbar("تنبيه", "يرجى اختيار نوع الحساب");
      return;
    }
    if (firstNameController.text.isEmpty ||
        lastNameController.text.isEmpty ||
        emailController.text.isEmpty ||
        passwordController.text.isEmpty) {
      Get.snackbar("خطأ", "يرجى تعبئة جميع الحقول");
      return;
    }
    Get.to(() => const UploadDocsScreen());
  }

  Future<void> updateProfile({
    required String fname,
    required String lname,
    required String phone,
  }) async {
    isLoading.value = true;
    final token = _box.read('token');
    try {
      var request =
          http.MultipartRequest('POST', Uri.parse(ApiConstants.updateProfile))
            ..headers.addAll({
              'Accept': 'application/json',
              'Authorization': 'Bearer $token',
            })
            ..fields.addAll({
              'first_name': fname,
              'last_name': lname,
              'phone': phone,
            });

      if (profileImage.value != null) {
        await _addFileToRequest(request, 'profile_photo', profileImage.value!);
      }

      var streamedResponse = await request.send();
      var response = await http.Response.fromStream(streamedResponse);
      final data = jsonDecode(response.body);

      if (response.statusCode == 200) {
        await _box.write('user_data', data['user']);
        user.value = UserModel.fromJson(data['user']);
        Get.back();
        Get.snackbar("نجاح", "تم الحفظ ✅");
      }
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

  Future<void> logout() async {
    try {
      final token = _box.read('token');
      if (token != null) {
        await http.post(
          Uri.parse(ApiConstants.logout),
          headers: {
            'Authorization': 'Bearer $token',
            'Accept': 'application/json',
          },
        );
      }
    } catch (_) {}
    _statusTimer?.cancel();
    if (!kIsWeb) {
      ZegoUIKitPrebuiltCallInvitationService().uninit();
    }
    await _box.erase();
    user.value = null;
    clearAll();
    Get.offAll(() => const AuthScreen());
  }

  void clearAll() {
    phoneController.clear();
    passwordController.clear();
    passwordConfirmController.clear();
    firstNameController.clear();
    lastNameController.clear();
    emailController.clear();
    dobController.clear();
    otpController.clear();
    profileImage.value = null;
    idFrontImage.value = null;
    idBackImage.value = null;
  }
}
