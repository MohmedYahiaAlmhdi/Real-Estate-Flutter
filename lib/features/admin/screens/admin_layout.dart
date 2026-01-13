import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:uni_pro_real_estate/features/admin/screens/bookings_management_screen.dart';

import '../controllers/admin_controller.dart';
import '../widgets/admin_header.dart';
import '../widgets/admin_sidebar.dart';
import 'admin_profile_screen.dart';
import 'dashboard_screen.dart';
import 'properties_management_screen.dart';
import 'requests_screen.dart';
import 'users_management_screen.dart';

class AdminLayout extends StatefulWidget {
  const AdminLayout({super.key});

  @override
  State<AdminLayout> createState() => _AdminLayoutState();
}

class _AdminLayoutState extends State<AdminLayout> {
  final GlobalKey<ScaffoldState> scaffoldKey = GlobalKey<ScaffoldState>();

  final List<Widget> pages = const [
    DashboardScreen(),
    UsersManagementScreen(),
    RequestsScreen(),
    PropertiesManagementScreen(),
    BookingsManagementScreen(),
    AdminProfileScreen(),
  ];

  @override
  Widget build(BuildContext context) {
    final AdminController controller = Get.put(AdminController());

    return SafeArea(
      child: Scaffold(
        key: scaffoldKey,
        backgroundColor: context.theme.scaffoldBackgroundColor,
        drawer: context.width < 800
            ? const Drawer(child: AdminSidebar(isDrawer: true))
            : null,
        body: Row(
          children: [
            if (context.width >= 800) const AdminSidebar(isDrawer: false),
            Expanded(
              child: Column(
                children: [
                  AdminHeader(
                    onMenuTap: () => scaffoldKey.currentState?.openDrawer(),
                    showMenuButton: context.width < 800,
                  ),
                  Expanded(
                    child: Container(
                      padding: const EdgeInsets.all(20),
                      child: Obx(
                        () => IndexedStack(
                          index: controller.selectedIndex.value,
                          children: pages,
                        ),
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}
