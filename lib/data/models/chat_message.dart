class ChatMessage {
  final int id;
  final String text;
  final bool isMe;
  final String time;

  ChatMessage({
    required this.id,
    required this.text,
    required this.isMe,
    required this.time,
  });

  factory ChatMessage.fromJson(Map<String, dynamic> json, int myId) {
    String formattedTime = "";
    if (json['created_at'] != null) {
      try {
        String rawDate = json['created_at'].toString();
        if (rawDate.contains(' ')) {
          formattedTime = rawDate.split(' ')[1].substring(0, 5);
        } else if (rawDate.length >= 16) {
          formattedTime = rawDate.substring(11, 16);
        } else {
          formattedTime = rawDate;
        }
      } catch (e) {
        formattedTime = "--:--";
      }
    }

    return ChatMessage(
      id: json['id'] ?? 0,
      text: json['message'] ?? "",
      isMe: (json['sender_id']?.toString() == myId.toString()),
      time: formattedTime,
    );
  }
}
