/// One line of an Assistant conversation (device only, docs/PRIVACY.md).
class ChatMessage {
  const ChatMessage({required this.fromUser, required this.text});

  final bool fromUser;
  final String text;

  Map<String, Object?> toJson() => {'u': fromUser, 't': text};

  factory ChatMessage.fromJson(Map<String, Object?> j) =>
      ChatMessage(fromUser: j['u'] as bool, text: j['t'] as String);

  @override
  bool operator ==(Object other) =>
      other is ChatMessage && other.fromUser == fromUser && other.text == text;

  @override
  int get hashCode => Object.hash(fromUser, text);
}
