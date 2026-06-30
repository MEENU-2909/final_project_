/// ChatListModel represents a chat conversation in the chat list
class ChatListModel {
  final String receiverId;
  final String username;
  final String userImage;
  final String lastMessage;
  final int timestamp;

  ChatListModel({
    required this.receiverId,
    required this.username,
    required this.userImage,
    required this.lastMessage,
    required this.timestamp,
  });

  /// Convert ChatListModel to a Map for Firebase storage
  Map<String, dynamic> toMap() {
    return {
      'receiverId': receiverId,
      'username': username,
      'userImage': userImage,
      'lastMessage': lastMessage,
      'timestamp': timestamp,
    };
  }

  /// Create ChatListModel from a Map (Firebase data)
  factory ChatListModel.fromMap(Map<String, dynamic> map) {
    return ChatListModel(
      receiverId: map['receiverId'] as String? ?? '',
      username: map['username'] as String? ?? '',
      userImage: map['userImage'] as String? ?? '',
      lastMessage: map['lastMessage'] as String? ?? '',
      timestamp: map['timestamp'] as int? ?? 0,
    );
  }

  /// Create a copy of ChatListModel with modified fields
  ChatListModel copyWith({
    String? receiverId,
    String? username,
    String? userImage,
    String? lastMessage,
    int? timestamp,
  }) {
    return ChatListModel(
      receiverId: receiverId ?? this.receiverId,
      username: username ?? this.username,
      userImage: userImage ?? this.userImage,
      lastMessage: lastMessage ?? this.lastMessage,
      timestamp: timestamp ?? this.timestamp,
    );
  }

  @override
  String toString() {
    return 'ChatListModel(receiverId: $receiverId, username: $username, userImage: $userImage, lastMessage: $lastMessage, timestamp: $timestamp)';
  }
}
