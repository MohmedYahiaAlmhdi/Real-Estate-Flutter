import 'package:flutter/material.dart';
import 'package:get/get.dart';

import '../../../../core/constants/api_constants.dart';
import '../../../../core/constants/app_colors.dart';
import '../controllers/chat_controller.dart';
import 'chat_screen.dart';

class ConversationsScreen extends StatelessWidget {
  const ConversationsScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final controller = Get.put(ChatController());

    return Scaffold(
      appBar: AppBar(title: Text("messages_title".tr)),
      body: Obx(() {
        if (controller.isLoading.value) {
          return const Center(
            child: CircularProgressIndicator(color: AppColors.primary),
          );
        }

        if (controller.conversations.isEmpty) {
          return Center(
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Icon(
                  Icons.chat_bubble_outline,
                  size: 80,
                  color: Colors.grey[300],
                ),
                const SizedBox(height: 20),
                Text(
                  "no_conversations".tr,
                  style: TextStyle(color: Colors.grey),
                ),
              ],
            ),
          );
        }

        return RefreshIndicator(
          onRefresh: () async => controller.fetchConversations(),
          color: AppColors.primary,
          child: ListView.separated(
            padding: const EdgeInsets.all(20),
            itemCount: controller.conversations.length,
            separatorBuilder: (c, i) => const Divider(),
            itemBuilder: (context, index) {
              final chat = controller.conversations[index];

              final name = "${chat['first_name']} ${chat['last_name']}";
              final msg = chat['message'] ?? "";

              String? imgUrl;
              if (chat['profile_photo_path'] != null) {
                imgUrl =
                    "${ApiConstants.storageUrl}/${chat['profile_photo_path']}";
              }

              String time = "";
              if (chat['created_at'] != null) {
                time = chat['created_at'].toString().substring(11, 16);
              }

              return ListTile(
                contentPadding: EdgeInsets.zero,
                onTap: () => Get.to(
                  () => const ChatScreen(),
                  arguments: {
                    'id': chat['id'],
                    'name': name,
                    'image': imgUrl,
                  },
                ),
                leading: CircleAvatar(
                  radius: 25,
                  backgroundColor: AppColors.primary.withValues(alpha: 0.1),
                  backgroundImage: imgUrl != null ? NetworkImage(imgUrl) : null,
                  child: imgUrl == null
                      ? Text(
                          name.isNotEmpty ? name[0] : "?",
                          style: const TextStyle(
                            color: AppColors.primary,
                            fontWeight: FontWeight.bold,
                          ),
                        )
                      : null,
                ),
                title: Text(
                  name,
                  style: const TextStyle(fontWeight: FontWeight.bold),
                ),
                subtitle: Text(
                  msg,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                ),
                trailing: FittedBox(
                  fit: BoxFit.scaleDown,
                  child: Column(
                    mainAxisAlignment: MainAxisAlignment.center,
                    crossAxisAlignment: CrossAxisAlignment.end,
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Text(
                        time,
                        style: const TextStyle(
                          fontSize: 12,
                          color: Colors.grey,
                        ),
                      ),
                      if (chat['is_read'] == 0 &&
                          chat['sender_id'] == chat['id'])
                        Container(
                          margin: const EdgeInsets.only(top: 2),
                          padding: const EdgeInsets.all(6),
                          decoration: const BoxDecoration(
                            color: AppColors.secondary,
                            shape: BoxShape.circle,
                          ),
                          child: const Text(
                            "1",
                            style: TextStyle(
                              color: Colors.white,
                              fontSize: 10,
                              height: 1,
                            ),
                          ),
                        ),
                    ],
                  ),
                ),
              );
            },
          ),
        );
      }),
    );
  }
}
