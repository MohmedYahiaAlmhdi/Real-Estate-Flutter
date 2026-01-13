import 'dart:async';
import 'dart:convert';

import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:get_storage/get_storage.dart';
import 'package:http/http.dart' as http;
import 'package:image_picker/image_picker.dart';
import 'package:path_provider/path_provider.dart';
import 'package:record/record.dart';
import 'package:zego_uikit_prebuilt_call/zego_uikit_prebuilt_call.dart';
import 'package:zego_uikit_signaling_plugin/zego_uikit_signaling_plugin.dart';

import '../../../../core/constants/api_constants.dart';

class ChatController extends GetxController {
  late ScrollController scrollController;
  final _box = GetStorage();

  final ImagePicker _picker = ImagePicker();
  final AudioRecorder _audioRecorder = AudioRecorder();

  var otherUserId = 0.obs;
  var ownerName = "مستخدم".obs;
  var ownerImage = "".obs;

  var messages = <dynamic>[].obs;
  var conversations = <dynamic>[].obs;
  var isLoading = false.obs;
  var isRecording = false.obs;
  Timer? _timer;

  @override
  void onInit() {
    super.onInit();
    scrollController = ScrollController();
    fetchConversations();
    _initZegoService();
  }

  @override
  void onClose() {
    _timer?.cancel();
    scrollController.dispose();
    _audioRecorder.dispose();
    super.onClose();
  }

  void _initZegoService() {
    final userData = _box.read('user_data') ?? _box.read('user');
    if (userData != null && userData['id'] != null) {
      String userId = userData['id'].toString();
      String userName = userData['name'] ?? "User $userId";

      try {
        ZegoUIKitPrebuiltCallInvitationService().init(
          appID: 217902822,
          appSign:
              "6f16dfe4030b98ccb51747b47deca7715b0982b7242c3b8eee0ddbefef6364af",
          userID: userId,
          userName: userName,
          plugins: [ZegoUIKitSignalingPlugin()],
        );
        if (kDebugMode) {
          print("✅ Zego Service Initialized for User: $userId");
        }
      } catch (e) {
        if (kDebugMode) {
          print("❌ Error initializing Zego: $e");
        }
      }
    }
  }

  void enterChat(Map<String, dynamic> args) {
    if (args.containsKey('id')) {
      _timer?.cancel();
      messages.clear();
      isLoading.value = true;

      try {
        otherUserId.value = int.parse(args['id'].toString());
      } catch (e) {
        otherUserId.value = 0;
      }

      ownerName.value = args['name'] ?? "مستخدم";
      ownerImage.value = args['image'] ?? "";

      fetchMessages();

      _timer = Timer.periodic(const Duration(seconds: 3), (timer) {
        fetchMessages(isBackground: true);
      });
    }
  }

  Future<void> fetchConversations() async {
    if (conversations.isEmpty) isLoading.value = true;
    final token = _box.read('token');
    try {
      final response = await http.get(
        Uri.parse(ApiConstants.getConversations),
        headers: {
          'Authorization': 'Bearer $token',
          'Accept': 'application/json',
        },
      );

      if (response.statusCode == 200) {
        final data = jsonDecode(response.body);
        if (data['status'] == true) {
          conversations.value = data['data'];
        }
      }
    } catch (e) {
      if (kDebugMode) print("Error Fetching Conversations: $e");
    } finally {
      isLoading.value = false;
    }
  }

  Future<void> fetchMessages({bool isBackground = false}) async {
    if (otherUserId.value == 0) return;
    if (!isBackground && messages.isEmpty) isLoading.value = true;

    final token = _box.read('token');

    dynamic myUser = _box.read('user') ?? _box.read('user_data');

    final String myId = (myUser != null && myUser['id'] != null)
        ? myUser['id'].toString()
        : "0";

    if (!isBackground) {
      if (kDebugMode) {
        print("🔍 DEBUG INFO:");
      }
      if (kDebugMode) {
        print("👤 My ID (from Storage): $myId");
      }
    }

    try {
      final response = await http.get(
        Uri.parse(ApiConstants.getMessages(otherUserId.value)),
        headers: {
          'Authorization': 'Bearer $token',
          'Accept': 'application/json',
        },
      );

      if (response.statusCode == 200) {
        final data = jsonDecode(response.body);
        if (data['status'] == true) {
          var list = List.from(data['data']).map((e) {
            final String senderId = e['sender_id'].toString();

            e['isMe'] = senderId == myId;

            return e;
          }).toList();

          if (messages.length != list.length) {
            messages.value = list;
            if (!isBackground) _scrollToBottom();
          } else if (list.isNotEmpty && messages.isNotEmpty) {
            if (list.last['id'] != messages.last['id']) {
              messages.value = list;
              if (!isBackground) _scrollToBottom();
            }
          }
        }
      }
    } catch (e) {
      if (kDebugMode) print("Error fetching messages: $e");
    } finally {
      if (!isBackground) isLoading.value = false;
    }
  }

  Future<void> sendMessage(String text) async {
    if (text.trim().isEmpty || otherUserId.value == 0) return;

    messages.add({
      'message': text,
      'isMe': true,
      'created_at': DateTime.now().toString(),
      'id': -1,
    });
    _scrollToBottom();

    final token = _box.read('token');
    try {
      await http.post(
        Uri.parse(ApiConstants.sendMessage),
        headers: {
          'Authorization': 'Bearer $token',
          'Accept': 'application/json',
          'Content-Type': 'application/json',
        },
        body: jsonEncode({'receiver_id': otherUserId.value, 'message': text}),
      );
      fetchMessages(isBackground: true);
    } catch (e) {
      if (kDebugMode) print("Error sending message: $e");
    }
  }

  Future<void> pickAndSendImage() async {
    final XFile? image = await _picker.pickImage(
      source: ImageSource.gallery,
      imageQuality: 70,
    );
    if (image != null) {
      await _uploadMedia(image.path, 'image');
    }
  }

  Future<void> startRecording() async {
    try {
      if (await _audioRecorder.hasPermission()) {
        final directory = await getApplicationDocumentsDirectory();
        final path =
            '${directory.path}/record_${DateTime.now().millisecondsSinceEpoch}.aac';

        await _audioRecorder.start(
          const RecordConfig(encoder: AudioEncoder.aacLc),
          path: path,
        );
        isRecording.value = true;
      }
    } catch (e) {
      if (kDebugMode) print("Start recording error: $e");
    }
  }

  Future<void> stopRecording() async {
    try {
      final path = await _audioRecorder.stop();
      isRecording.value = false;
      if (path != null) {
        await _uploadMedia(path, 'voice');
      }
    } catch (e) {
      if (kDebugMode) print("Stop recording error: $e");
    }
  }

  Future<void> _uploadMedia(String filePath, String type) async {
    if (otherUserId.value == 0) return;

    final token = _box.read('token');
    try {
      var request = http.MultipartRequest(
        'POST',
        Uri.parse(ApiConstants.sendMessage),
      );

      request.headers.addAll({
        'Authorization': 'Bearer $token',
        'Accept': 'application/json',
      });

      request.fields['receiver_id'] = otherUserId.value.toString();
      request.fields['message'] = type == 'image'
          ? 'Sent an image'
          : 'Sent a voice note';

      request.files.add(await http.MultipartFile.fromPath(type, filePath));

      var streamedResponse = await request.send();
      if (streamedResponse.statusCode == 200) {
        fetchMessages(isBackground: true);
      }
    } catch (e) {
      if (kDebugMode) print("Upload error ($type): $e");
    }
  }

  void _scrollToBottom() {
    Future.delayed(const Duration(milliseconds: 100), () {
      if (scrollController.hasClients) {
        scrollController.animateTo(
          scrollController.position.maxScrollExtent,
          duration: const Duration(milliseconds: 300),
          curve: Curves.easeOut,
        );
      }
    });
  }
}
