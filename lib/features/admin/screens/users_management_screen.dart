import 'package:flutter/material.dart';
import 'package:get/get.dart';

import '../../../../data/models/user_model.dart';
import '../controllers/admin_controller.dart';

class UsersManagementScreen extends StatelessWidget {
  const UsersManagementScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final AdminController controller = Get.find();
    final isDark = context.isDarkMode;

    return Scaffold(
      backgroundColor: context.theme.scaffoldBackgroundColor,
      body: Column(
        children: [
          Row(
            children: [
              Container(
                padding: const EdgeInsets.all(10),
                decoration: BoxDecoration(
                  color: context.theme.colorScheme.primaryContainer,
                  borderRadius: BorderRadius.circular(12),
                ),
                child: Icon(
                  Icons.group_outlined,
                  color: context.theme.colorScheme.primary,
                  size: 26,
                ),
              ),
              const SizedBox(width: 14),
              Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    "المستخدمين",
                    style: context.textTheme.headlineSmall?.copyWith(
                      fontWeight: FontWeight.bold,
                      fontSize: 20,
                    ),
                  ),
                  Obx(
                    () => Text(
                      "${controller.allUsers.length} نشط",
                      style: context.textTheme.bodySmall?.copyWith(
                        color: Colors.grey,
                      ),
                    ),
                  ),
                ],
              ),
              const Spacer(),
              IconButton.filledTonal(
                onPressed: controller.fetchAllUsers,
                icon: const Icon(Icons.refresh_rounded),
              ),
            ],
          ),
          const SizedBox(height: 20),

          Expanded(
            child: Obx(() {
              if (controller.isLoading.value && controller.allUsers.isEmpty) {
                return const Center(child: CircularProgressIndicator());
              }
              if (controller.allUsers.isEmpty) {
                return const Center(child: Text("لا يوجد مستخدمين"));
              }

              return GridView.builder(
                padding: const EdgeInsets.only(bottom: 80),
                gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
                  crossAxisCount: context.width > 1100
                      ? 3
                      : (context.width > 700 ? 2 : 1),
                  crossAxisSpacing: 16,
                  mainAxisSpacing: 16,
                  mainAxisExtent: 125,
                ),
                itemCount: controller.allUsers.length,
                itemBuilder: (context, index) {
                  return _UserCard(
                    user: controller.allUsers[index],
                    isDark: isDark,
                  );
                },
              );
            }),
          ),
        ],
      ),
    );
  }
}

class _UserCard extends StatelessWidget {
  final UserModel user;
  final bool isDark;

  final AdminController controller = Get.find();

  _UserCard({super.key, required this.user, required this.isDark});

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: context.theme.cardColor,
        borderRadius: BorderRadius.circular(20),
        border: isDark
            ? Border.all(color: Colors.white10)
            : Border.all(color: Colors.grey.shade100),
        boxShadow: [
          BoxShadow(
            color: isDark ? Colors.black45 : Colors.grey.withValues(alpha: 0.1),
            blurRadius: 12,
            offset: const Offset(0, 6),
          ),
        ],
      ),
      child: Row(
        children: [
          Container(
            width: 60,
            height: 60,
            decoration: BoxDecoration(
              shape: BoxShape.circle,
              color: Colors.grey.shade200,
              border: isDark ? Border.all(color: Colors.white10) : null,
            ),
            child: ClipOval(
              child: user.profilePhotoUrl != null
                  ? Image.network(
                      user.profilePhotoUrl!,
                      fit: BoxFit.cover,
                      width: 60,
                      height: 60,
                      errorBuilder: (context, error, stackTrace) =>
                          _buildPlaceholder(),
                    )
                  : _buildPlaceholder(),
            ),
          ),
          const SizedBox(width: 14),

          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Text(
                  "${user.firstName} ${user.lastName}",
                  style: const TextStyle(fontWeight: FontWeight.bold),
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                ),
                Text(
                  user.phone ?? "-",
                  style: const TextStyle(color: Colors.grey, fontSize: 12),
                ),
                Text(
                  user.email ?? "",
                  style: const TextStyle(color: Colors.grey, fontSize: 10),
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                ),
              ],
            ),
          ),

          Column(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Column(
                children: [
                  _Badge(
                    text: user.role ?? 'User',
                    color: user.role == 'owner' ? Colors.blue : Colors.teal,
                    isSolid: true,
                  ),
                  const SizedBox(height: 5),
                  _Badge(
                    text: user.status ?? 'Active',
                    color: user.status == 'approved'
                        ? Colors.green
                        : Colors.orange,
                    isOutline: true,
                  ),
                ],
              ),

              const SizedBox(height: 5),
              InkWell(
                onTap: () {
                  Get.defaultDialog(
                    title: "تنبيه",
                    titleStyle: const TextStyle(
                      color: Colors.red,
                      fontWeight: FontWeight.bold,
                    ),
                    middleText: "هل أنت متأكد من حذف هذا المستخدم نهائياً؟",
                    textConfirm: "نعم، حذف",
                    textCancel: "إلغاء",
                    confirmTextColor: Colors.white,
                    buttonColor: Colors.red,
                    cancelTextColor: Colors.black,
                    onConfirm: () {
                      controller.deleteUser(user.id!);
                      Get.back();
                    },
                  );
                },
                child: Container(
                  padding: const EdgeInsets.all(6),
                  decoration: BoxDecoration(
                    color: Colors.red.withValues(alpha: 0.1),
                    shape: BoxShape.circle,
                  ),
                  child: const Icon(
                    Icons.delete_outline,
                    color: Colors.red,
                    size: 20,
                  ),
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildPlaceholder() {
    return Center(
      child: Text(
        user.firstName != null && user.firstName!.isNotEmpty
            ? user.firstName![0].toUpperCase()
            : "U",
        style: const TextStyle(fontWeight: FontWeight.bold),
      ),
    );
  }
}

class _Badge extends StatelessWidget {
  final String text;
  final Color color;
  final bool isOutline, isSolid;
  const _Badge({
    required this.text,
    required this.color,
    this.isOutline = false,
    this.isSolid = false,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
      decoration: BoxDecoration(
        color: isSolid
            ? color
            : (isOutline ? Colors.transparent : color.withValues(alpha: 0.1)),
        border: isOutline
            ? Border.all(color: color.withValues(alpha: 0.6))
            : null,
        borderRadius: BorderRadius.circular(6),
      ),
      child: Text(
        text,
        style: TextStyle(
          color: isSolid ? Colors.white : color,
          fontSize: 10,
          fontWeight: FontWeight.bold,
        ),
      ),
    );
  }
}
