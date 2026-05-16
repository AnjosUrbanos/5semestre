class MessageModel {
  final String id;
  final String senderId;
  final String senderName;
  final String senderAvatar;
  final String text;
  final DateTime createdAt;
  final bool isMine;

  MessageModel({
    required this.id,
    required this.senderId,
    required this.senderName,
    required this.senderAvatar,
    required this.text,
    required this.createdAt,
    required this.isMine,
  });

  // Vem do backend (via API ou Socket)
  factory MessageModel.fromJson(
    Map<String, dynamic> json,
    String currentUserId,
  ) {
    final sender = json['sender'];
    final senderId = (sender is Map ? sender['_id'] : sender) ?? '';

    return MessageModel(
      id: json['_id'] ?? '',
      senderId: senderId.toString(),
      senderName: (sender is Map ? sender['nome'] : '') ?? '',
      senderAvatar: (sender is Map ? sender['avatar'] : '') ??
          'https://picsum.photos/seed/u/100',
      text: json['texto'] ?? json['text'] ?? '',
      createdAt: DateTime.tryParse(json['createdAt'] ?? '') ?? DateTime.now(),
      isMine: senderId.toString() == currentUserId,
    );
  }

  // Para criar mensagens locais (otimistas)
  factory MessageModel.local({
    required String text,
    required String userId,
    required String userName,
    required String userAvatar,
  }) {
    return MessageModel(
      id: 'local_${DateTime.now().millisecondsSinceEpoch}',
      senderId: userId,
      senderName: userName,
      senderAvatar: userAvatar,
      text: text,
      createdAt: DateTime.now(),
      isMine: true,
    );
  }
}