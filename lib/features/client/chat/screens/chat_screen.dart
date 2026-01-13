import 'package:audioplayers/audioplayers.dart';
import 'package:cached_network_image/cached_network_image.dart';
import 'package:flutter/foundation.dart'; // لاستخدام kIsWeb
import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:intl/intl.dart';
import 'package:zego_uikit/zego_uikit.dart';
import 'package:zego_uikit_prebuilt_call/zego_uikit_prebuilt_call.dart';

import '../../../../core/constants/app_colors.dart';
import '../controllers/chat_controller.dart';

class ChatScreen extends StatefulWidget {
  const ChatScreen({super.key});

  @override
  State<ChatScreen> createState() => _ChatScreenState();
}

class _ChatScreenState extends State<ChatScreen> {
  late ChatController controller;
  late TextEditingController _msgController;

  @override
  void initState() {
    super.initState();
    controller = Get.isRegistered<ChatController>()
        ? Get.find<ChatController>()
        : Get.put(ChatController());

    _msgController = TextEditingController();

    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (Get.arguments != null) {
        controller.enterChat(Get.arguments);
      }
    });
  }

  @override
  void dispose() {
    _msgController.dispose();
    super.dispose();
  }

  bool isSameDay(DateTime date1, DateTime date2) {
    return date1.year == date2.year &&
        date1.month == date2.month &&
        date1.day == date2.day;
  }

  String getFormattedDate(String dateString) {
    if (dateString.isEmpty) return "";
    try {
      final date = DateTime.parse(dateString);
      final now = DateTime.now();

      if (isSameDay(date, now)) {
        return "اليوم";
      } else if (isSameDay(date, now.subtract(const Duration(days: 1)))) {
        return "أمس";
      } else {
        return DateFormat('dd/MM/yyyy', 'en').format(date);
      }
    } catch (e) {
      return "";
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFE5DDD5),
      resizeToAvoidBottomInset: true,
      appBar: AppBar(
        backgroundColor: Colors.white,
        elevation: 1,
        leadingWidth: 40,
        leading: IconButton(
          icon: const Icon(Icons.arrow_back_ios, color: Colors.black, size: 20),
          onPressed: () => Get.back(),
        ),
        title: Row(
          children: [
            Obx(
              () => Stack(
                children: [
                  CircleAvatar(
                    radius: 20,
                    backgroundColor: Colors.grey[200],
                    backgroundImage: controller.ownerImage.value.isNotEmpty
                        ? NetworkImage(controller.ownerImage.value)
                        : null,
                    child: controller.ownerImage.value.isEmpty
                        ? const Icon(Icons.person, color: Colors.grey)
                        : null,
                  ),
                  Positioned(
                    bottom: 0,
                    right: 0,
                    child: Container(
                      width: 10,
                      height: 10,
                      decoration: BoxDecoration(
                        color: Colors.green,
                        shape: BoxShape.circle,
                        border: Border.all(color: Colors.white, width: 1.5),
                      ),
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(width: 10),
            Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Obx(
                  () => Text(
                    controller.ownerName.value,
                    style: const TextStyle(
                      color: Colors.black87,
                      fontSize: 16,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                ),
                Obx(
                  () => Text(
                    controller.isLoading.value
                        ? "updating".tr
                        : "active_now".tr,
                    style: TextStyle(
                      color: controller.isLoading.value
                          ? AppColors.primary
                          : Colors.grey[600],
                      fontSize: 11,
                    ),
                  ),
                ),
              ],
            ),
          ],
        ),

        // 🔥🔥🔥 التعديل هنا 🔥🔥🔥
        actions: [
          Obx(() {
            // 1. إذا لم يكن هناك مستخدم، لا تعرض شيئاً
            if (controller.otherUserId.value == 0) {
              return const SizedBox();
            }

            // 2. ✅ إذا كان ويب، أخفِ أزرار الاتصال تماماً لمنع الانهيار
            if (kIsWeb) {
              return const SizedBox();
            }

            // 3. إذا كان موبايل، اعرض أزرار Zego
            return Row(
              children: [
                ZegoSendCallInvitationButton(
                  isVideoCall: true,
                  resourceID: "zego_data",
                  invitees: [
                    ZegoUIKitUser(
                      id: controller.otherUserId.value.toString(),
                      name: controller.ownerName.value,
                    ),
                  ],
                  buttonSize: const Size(40, 40),
                  iconSize: const Size(24, 24),
                ),
                ZegoSendCallInvitationButton(
                  isVideoCall: false,
                  resourceID: "zego_data",
                  invitees: [
                    ZegoUIKitUser(
                      id: controller.otherUserId.value.toString(),
                      name: controller.ownerName.value,
                    ),
                  ],
                  buttonSize: const Size(40, 40),
                  iconSize: const Size(24, 24),
                ),
              ],
            );
          }),
        ],
      ),

      body: SafeArea(
        child: Column(
          children: [
            Expanded(
              child: Obx(() {
                if (controller.isLoading.value && controller.messages.isEmpty) {
                  return const Center(
                    child: CircularProgressIndicator(color: AppColors.primary),
                  );
                }

                return ListView.builder(
                  controller: controller.scrollController,
                  padding: const EdgeInsets.symmetric(
                    horizontal: 10,
                    vertical: 20,
                  ),
                  itemCount: controller.messages.length,
                  itemBuilder: (context, index) {
                    final data = controller.messages[index];
                    final msg = ChatMessage.fromMap(data);

                    bool showDateHeader = false;
                    if (index == 0) {
                      showDateHeader = true;
                    } else {
                      final prevData = controller.messages[index - 1];
                      if (data['created_at'] != null &&
                          prevData['created_at'] != null) {
                        try {
                          final currentDate = DateTime.parse(
                            data['created_at'],
                          );
                          final prevDate = DateTime.parse(
                            prevData['created_at'],
                          );
                          if (!isSameDay(currentDate, prevDate)) {
                            showDateHeader = true;
                          }
                        } catch (e) {}
                      }
                    }

                    return Column(
                      children: [
                        if (showDateHeader && data['created_at'] != null)
                          _DateHeader(
                            text: getFormattedDate(data['created_at']),
                          ),
                        _ModernMessageBubble(message: msg),
                      ],
                    );
                  },
                );
              }),
            ),
            _buildMessageInput(),
          ],
        ),
      ),
    );
  }

  Widget _buildMessageInput() {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 10),
      color: Colors.white,
      child: Row(
        children: [
          IconButton(
            icon: const Icon(
              Icons.image_outlined,
              color: AppColors.primary,
              size: 26,
            ),
            onPressed: () => controller.pickAndSendImage(),
          ),
          Expanded(
            child: Container(
              padding: const EdgeInsets.symmetric(horizontal: 15),
              decoration: BoxDecoration(
                color: const Color(0xFFF2F2F7),
                borderRadius: BorderRadius.circular(25),
                border: Border.all(color: Colors.grey.withValues(alpha: 0.2)),
              ),
              child: TextField(
                controller: _msgController,
                style: const TextStyle(fontSize: 16),
                minLines: 1,
                maxLines: 4,
                onChanged: (val) => setState(() {}),
                decoration: InputDecoration(
                  hintText: "write_message".tr,
                  hintStyle: const TextStyle(color: Colors.grey),
                  border: InputBorder.none,
                  contentPadding: const EdgeInsets.symmetric(vertical: 10),
                ),
              ),
            ),
          ),
          const SizedBox(width: 8),
          Obx(
            () => GestureDetector(
              onLongPress: () => controller.startRecording(),
              onLongPressUp: () => controller.stopRecording(),
              onTap: () {
                if (_msgController.text.trim().isNotEmpty) {
                  controller.sendMessage(_msgController.text);
                  _msgController.clear();
                  setState(() {});
                }
              },
              child: Container(
                padding: const EdgeInsets.all(10),
                decoration: BoxDecoration(
                  color: controller.isRecording.value
                      ? Colors.red
                      : AppColors.primary,
                  shape: BoxShape.circle,
                ),
                child: Icon(
                  controller.isRecording.value
                      ? Icons.mic
                      : (_msgController.text.isEmpty
                            ? Icons.mic_none
                            : Icons.send_rounded),
                  color: Colors.white,
                  size: 20,
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _DateHeader extends StatelessWidget {
  final String text;
  const _DateHeader({required this.text});

  @override
  Widget build(BuildContext context) {
    return Container(
      margin: const EdgeInsets.symmetric(vertical: 15),
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 4),
      decoration: BoxDecoration(
        color: const Color(0xFFE1F5FE),
        borderRadius: BorderRadius.circular(10),
        border: Border.all(color: Colors.blue.withValues(alpha: 0.1)),
      ),
      child: Text(
        text,
        style: TextStyle(
          color: Colors.grey[700],
          fontSize: 12,
          fontWeight: FontWeight.bold,
        ),
      ),
    );
  }
}

class ChatMessage {
  final String text;
  final bool isMe;
  final String time;
  final String? imageUrl;
  final String? voiceUrl;

  ChatMessage({
    required this.text,
    required this.isMe,
    required this.time,
    this.imageUrl,
    this.voiceUrl,
  });

  factory ChatMessage.fromMap(Map<String, dynamic> map) {
    String formattedTime = "";
    if (map['created_at'] != null) {
      try {
        String raw = map['created_at'].toString();
        formattedTime = raw.length > 16 ? raw.substring(11, 16) : raw;
      } catch (e) {
        formattedTime = "";
      }
    }
    return ChatMessage(
      text: map['message'] ?? "",
      isMe: map['isMe'] ?? false,
      time: formattedTime,
      imageUrl: map['image_url'],
      voiceUrl: map['voice_url'],
    );
  }
}

class _ModernMessageBubble extends StatelessWidget {
  final ChatMessage message;
  const _ModernMessageBubble({required this.message});

  @override
  Widget build(BuildContext context) {
    final isMe = message.isMe;
    return Align(
      alignment: isMe ? Alignment.centerRight : Alignment.centerLeft,
      child: ConstrainedBox(
        constraints: BoxConstraints(
          maxWidth: MediaQuery.of(context).size.width * 0.75,
        ),
        child: Container(
          margin: const EdgeInsets.only(bottom: 6),
          padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
          decoration: BoxDecoration(
            color: isMe ? AppColors.primary : Colors.white,
            boxShadow: [
              BoxShadow(
                color: Colors.black.withValues(alpha: 0.05),
                offset: const Offset(0, 1),
                blurRadius: 2,
              ),
            ],
            borderRadius: BorderRadius.only(
              topLeft: const Radius.circular(12),
              topRight: const Radius.circular(12),
              bottomLeft: isMe
                  ? const Radius.circular(12)
                  : const Radius.circular(0),
              bottomRight: isMe
                  ? const Radius.circular(0)
                  : const Radius.circular(12),
            ),
          ),
          child: Column(
            crossAxisAlignment: isMe
                ? CrossAxisAlignment.end
                : CrossAxisAlignment.start,
            mainAxisSize: MainAxisSize.min,
            children: [
              if (message.imageUrl != null)
                Padding(
                  padding: const EdgeInsets.only(bottom: 4),
                  child: ClipRRect(
                    borderRadius: BorderRadius.circular(8),
                    child: CachedNetworkImage(
                      imageUrl: message.imageUrl!,
                      placeholder: (context, url) => const SizedBox(
                        height: 150,
                        width: 150,
                        child: Center(
                          child: CircularProgressIndicator(strokeWidth: 2),
                        ),
                      ),
                      errorWidget: (context, url, error) =>
                          const Icon(Icons.error),
                      fit: BoxFit.cover,
                    ),
                  ),
                ),
              if (message.voiceUrl != null)
                _VoicePlayerWidget(url: message.voiceUrl!, isMe: isMe),
              if (message.text.isNotEmpty &&
                  message.text != "Sent an image" &&
                  message.text != "Sent a voice note")
                Text(
                  message.text,
                  style: TextStyle(
                    color: isMe ? Colors.white : Colors.black87,
                    fontSize: 15,
                    height: 1.3,
                  ),
                  textAlign: TextAlign.start,
                ),
              const SizedBox(height: 2),
              Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Text(
                    message.time,
                    style: TextStyle(
                      color: isMe ? Colors.white70 : Colors.grey[500],
                      fontSize: 10,
                    ),
                  ),
                  if (isMe) ...[
                    const SizedBox(width: 4),
                    const Icon(Icons.done_all, size: 14, color: Colors.white70),
                  ],
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _VoicePlayerWidget extends StatefulWidget {
  final String url;
  final bool isMe;
  const _VoicePlayerWidget({required this.url, required this.isMe});

  @override
  State<_VoicePlayerWidget> createState() => _VoicePlayerWidgetState();
}

class _VoicePlayerWidgetState extends State<_VoicePlayerWidget> {
  final AudioPlayer audioPlayer = AudioPlayer();
  bool isPlaying = false;

  @override
  void dispose() {
    audioPlayer.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        IconButton(
          padding: EdgeInsets.zero,
          constraints: const BoxConstraints(),
          icon: Icon(
            isPlaying ? Icons.pause_circle_filled : Icons.play_circle_filled,
            color: widget.isMe ? Colors.white : AppColors.primary,
            size: 35,
          ),
          onPressed: () async {
            if (isPlaying) {
              await audioPlayer.pause();
              if (mounted) setState(() => isPlaying = false);
            } else {
              await audioPlayer.play(UrlSource(widget.url));
              if (mounted) setState(() => isPlaying = true);
              audioPlayer.onPlayerComplete.listen((event) {
                if (mounted) setState(() => isPlaying = false);
              });
            }
          },
        ),
        const SizedBox(width: 8),
        Text(
          "voice_note".tr,
          style: TextStyle(
            color: widget.isMe ? Colors.white70 : Colors.black54,
            fontSize: 13,
          ),
        ),
      ],
    );
  }
}
