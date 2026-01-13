import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:get_storage/get_storage.dart';
import 'package:google_nav_bar/google_nav_bar.dart';
import 'package:line_icons/line_icons.dart';

import '../../../../core/constants/app_colors.dart';
import '../../../auth/controllers/auth_controller.dart';
import '../../../owner/properties/screens/my_properties_screen.dart';
import '../../../owner/properties/screens/owner_bookings_screen.dart';
import '../../bookings_history/screens/bookings_history_screen.dart';
import '../../favorites/screens/favorites_screen.dart';
import '../../profile/screens/profile_screen.dart';
import '../controllers/home_controller.dart';
import '../screens/home_screen.dart';

class MainLayout extends StatelessWidget {
  const MainLayout({super.key});

  @override
  Widget build(BuildContext context) {
    final HomeController controller = Get.put(
      HomeController(),
      permanent: true,
    );
    if (!Get.isRegistered<AuthController>()) Get.put(AuthController());

    final box = GetStorage();
    final String role = box.read('role') ?? 'renter';
    final bool isOwner = role == 'owner';

    List<Widget> screens;
    List<GButton> tabs;

    if (isOwner) {
      screens = [
        const HomeScreen(),
        const FavoritesScreen(),
        const BookingsHistoryScreen(),
        const MyPropertiesScreen(),
        const OwnerBookingsScreen(),
        const ProfileScreen(),
      ];
      tabs = [
        GButton(icon: LineIcons.home, text: 'home'.tr),
        GButton(icon: LineIcons.heart, text: 'favorites'.tr),
        GButton(icon: LineIcons.calendar, text: 'my_bookings'.tr),
        GButton(icon: LineIcons.building, text: 'my_properties'.tr),
        GButton(icon: LineIcons.list, text: 'requests'.tr),
        GButton(icon: LineIcons.user, text: 'profile'.tr),
      ];
    } else {
      screens = [
        const HomeScreen(),
        const FavoritesScreen(),
        const BookingsHistoryScreen(),
        const ProfileScreen(),
      ];
      tabs = [
        GButton(icon: LineIcons.home, text: 'home'.tr),
        GButton(icon: LineIcons.heart, text: 'favorites'.tr),
        GButton(icon: LineIcons.calendar, text: 'bookings'.tr),
        GButton(icon: LineIcons.user, text: 'profile'.tr),
      ];
    }

    return Scaffold(
      body: Obx(() {
        int index = controller.currentIndex.value;
        if (index >= screens.length) {
          index = 0;
          controller.currentIndex.value = 0;
        }
        return IndexedStack(index: index, children: screens);
      }),

      bottomNavigationBar: Container(
        decoration: BoxDecoration(
          color: context.theme.cardColor,
          boxShadow: [
            BoxShadow(
              blurRadius: 20,
              color: Colors.black.withValues(alpha: 0.1),
              offset: const Offset(0, -5),
            ),
          ],
        ),
        child: SafeArea(
          child: LayoutBuilder(
            builder: (context, constraints) {
              return Padding(
                padding: const EdgeInsets.symmetric(
                  horizontal: 8.0,
                  vertical: 8,
                ),
                child: Obx(
                  () => FittedBox(
                    fit: BoxFit.scaleDown,
                    child: ConstrainedBox(
                      constraints: BoxConstraints(
                        minWidth: constraints.maxWidth,
                      ),
                      child: GNav(
                        gap: isOwner ? 4 : 8,
                        activeColor: Colors.white,
                        iconSize: isOwner ? 20 : 24,
                        padding: EdgeInsets.symmetric(
                          horizontal: isOwner ? 10 : 15,
                          vertical: 12,
                        ),
                        duration: const Duration(milliseconds: 400),
                        tabBackgroundColor: AppColors.primary,
                        color: Colors.grey[600],
                        tabs: tabs,
                        selectedIndex:
                            controller.currentIndex.value >= tabs.length
                            ? 0
                            : controller.currentIndex.value,
                        onTabChange: (index) {
                          controller.currentIndex.value = index;
                          if (index == 0) {
                            controller.fetchAllApartments();
                          }
                        },
                      ),
                    ),
                  ),
                ),
              );
            },
          ),
        ),
      ),
    );
  }
}
