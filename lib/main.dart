import 'package:firebase_core/firebase_core.dart';
import 'package:firebase_messaging/firebase_messaging.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:get_storage/get_storage.dart';
import 'package:zego_uikit_prebuilt_call/zego_uikit_prebuilt_call.dart';

import 'core/localization/messages.dart';
import 'core/services/settings_service.dart';
import 'core/theme/app_theme.dart';
import 'features/admin/screens/admin_layout.dart';
import 'features/auth/controllers/auth_controller.dart';
import 'features/auth/screens/auth_screen.dart';
import 'features/auth/screens/otp_screen.dart';
import 'features/auth/screens/register_info_screen.dart';
import 'features/auth/screens/upload_docs_screen.dart';
import 'features/client/booking/controllers/my_bookings_controller.dart';
import 'features/client/home/screens/main_layout.dart';
import 'features/intro/onboarding/onboarding_screen.dart';
import 'features/intro/splash/splash_screen.dart';
import 'features/owner/properties/controllers/owner_bookings_controller.dart';
import 'firebase_options.dart';

@pragma('vm:entry-point')
Future<void> _firebaseMessagingBackgroundHandler(RemoteMessage message) async {
  await Firebase.initializeApp(options: DefaultFirebaseOptions.currentPlatform);
  if (kDebugMode) {
    print("📩 استلام إشعار في الخلفية: ${message.data}");
  }
}

void _handleAccountStatusChange(RemoteMessage message) {
  if (kDebugMode) {
    print("DEBUG: Received Action: ${message.data['action']}");
  }

  final box = GetStorage();
  var userData = box.read('user_data');

  if (message.data['action'] == 'account_approved') {
    if (userData != null) {
      userData['status'] = 'approved';
      box.write('user_data', userData);

      if (Get.currentRoute == '/AuthScreen' || Get.currentRoute == '/') {
        Get.offAllNamed('/MainLayout');

        Get.snackbar(
          "تم التفعيل ✅",
          "مبروك! تمت الموافقة على حسابك، أهلاً بك.",
          backgroundColor: Colors.green,
          colorText: Colors.white,
          duration: const Duration(seconds: 5),
          icon: const Icon(Icons.check_circle, color: Colors.white),
        );
      }
    }
  } else if (message.data['action'] == 'account_rejected') {
    if (userData != null) {
      userData['status'] = 'rejected';
      box.write('user_data', userData);

      Get.offAllNamed('/AuthScreen');

      Get.defaultDialog(
        title: "تم رفض الحساب ❌",
        middleText:
            "عذراً، لم تتم الموافقة على طلب انضمامك. يرجى مراجعة الإدارة.",
        textConfirm: "حسناً",
        confirmTextColor: Colors.white,
        buttonColor: Colors.red,
        onConfirm: () => Get.back(),
      );
    }
  }
}

final GlobalKey<NavigatorState> navigatorKey = GlobalKey<NavigatorState>();

void main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await Firebase.initializeApp(options: DefaultFirebaseOptions.currentPlatform);
  FirebaseMessaging.onBackgroundMessage(_firebaseMessagingBackgroundHandler);

  await GetStorage.init();
  final box = GetStorage();

  if (!kIsWeb) {
    ZegoUIKitPrebuiltCallInvitationService().setNavigatorKey(navigatorKey);
  }

  FirebaseMessaging messaging = FirebaseMessaging.instance;
  await messaging.requestPermission(alert: true, badge: true, sound: true);

  FirebaseMessaging.onMessage.listen((RemoteMessage message) {
    if (kDebugMode) {
      print('📩 إشعار مستلم (Foreground): ${message.data}');
    }

    if (message.data['action'] == 'account_approved' ||
        message.data['action'] == 'account_rejected') {
      _handleAccountStatusChange(message);
    } else {
      if (Get.isRegistered<MyBookingsController>()) {
        Get.find<MyBookingsController>().fetchMyBookings();
      }
      if (Get.isRegistered<OwnerBookingsController>()) {
        Get.find<OwnerBookingsController>().fetchOwnerBookings();
      }

      if (message.notification != null) {
        Get.snackbar(
          message.notification!.title ?? 'تنبيه',
          message.notification!.body ?? 'لديك إشعار جديد',
          backgroundColor: Colors.white,
          colorText: Colors.black,
          icon: const Icon(Icons.notifications_active, color: Colors.blue),
          snackPosition: SnackPosition.TOP,
        );
      }
    }
  });

  FirebaseMessaging.onMessageOpenedApp.listen((RemoteMessage message) {
    print('📩 تم فتح التطبيق من الإشعار: ${message.data}');
    _handleAccountStatusChange(message);
  });

  RemoteMessage? initialMessage = await FirebaseMessaging.instance
      .getInitialMessage();
  if (initialMessage != null) {
    WidgetsBinding.instance.addPostFrameCallback((_) {
      _handleAccountStatusChange(initialMessage);
    });
  }

  await Get.putAsync(() => SettingsService().init());
  Get.put(AuthController(), permanent: true);

  runApp(const MyApp());
}

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    final SettingsService settings = Get.find();

    return GetMaterialApp(
      title: 'Elite Real Estate',
      debugShowCheckedModeBanner: false,
      navigatorKey: navigatorKey,
      theme: AppTheme.light,
      darkTheme: AppTheme.dark,
      themeMode: settings.isDarkMode.value ? ThemeMode.dark : ThemeMode.light,
      translations: AppMessages(),
      locale: Locale(settings.currentLang.value),
      fallbackLocale: const Locale('ar'),
      initialRoute: '/',
      getPages: [
        GetPage(name: '/', page: () => const SplashScreen()),
        GetPage(
          name: '/OnboardingScreen',
          page: () => const OnboardingScreen(),
        ),
        GetPage(name: '/AuthScreen', page: () => const AuthScreen()),
        GetPage(name: '/OTPScreen', page: () => const OTPScreen()),
        GetPage(
          name: '/RegisterInfoScreen',
          page: () => const RegisterInfoScreen(),
        ),
        GetPage(
          name: '/UploadDocsScreen',
          page: () => const UploadDocsScreen(),
        ),
        GetPage(name: '/AdminDashboard', page: () => const AdminLayout()),
        GetPage(name: '/MainLayout', page: () => const MainLayout()),
      ],
    );
  }
}
