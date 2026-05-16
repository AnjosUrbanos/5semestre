import 'package:flutter/material.dart';
import '../data/models/message_model.dart';
import '../data/services/api_service.dart';
import '../data/services/socket_service.dart';

class ChatViewModel extends ChangeNotifier {
  final ApiService _api = ApiService();
  final SocketService _socket = SocketService();

  List<MessageModel> _messages = [];
  bool _isLoading = false;
  String? _errorMessage;
  String? _currentConversationId;

  List<MessageModel> get messages => _messages;
  bool get isLoading => _isLoading;
  String? get errorMessage => _errorMessage;

  /// Entra numa conversa: busca histórico + escuta socket.
  Future<void> openConversation(
    String conversationId,
    String currentUserId,
  ) async {
    _currentConversationId = conversationId;
    _isLoading = true;
    _errorMessage = null;
    _messages = [];
    notifyListeners();

    // Tenta buscar do backend
    try {
      final response = await _api.getMessages(conversationId);
      if (response.statusCode == 200) {
        final List data = response.data;
        _messages = data
            .map((j) => MessageModel.fromJson(j, currentUserId))
            .toList();
      }
    } catch (e) {
      // Fallback: mensagens mock (UI funciona mesmo sem backend pronto)
      _messages = _mockMessages(currentUserId);
      debugPrint('Usando mock de mensagens: $e');
    }

    // Entra na sala do socket
    _socket.joinRoom(conversationId);

    // Escuta novas mensagens em tempo real
    _socket.onNewMessage((data) {
      try {
        final msg = MessageModel.fromJson(
          Map<String, dynamic>.from(data),
          currentUserId,
        );
        if (!_messages.any((m) => m.id == msg.id)) {
          _messages.add(msg);
          notifyListeners();
        }
      } catch (e) {
        debugPrint('Erro ao processar nova mensagem: $e');
      }
    });

    _isLoading = false;
    notifyListeners();
  }

  /// Envia mensagem (otimista: adiciona localmente antes da resposta).
  Future<void> sendMessage({
    required String texto,
    required String userId,
    required String userName,
    required String userAvatar,
  }) async {
    if (texto.trim().isEmpty || _currentConversationId == null) return;

    final localMsg = MessageModel.local(
      text: texto.trim(),
      userId: userId,
      userName: userName,
      userAvatar: userAvatar,
    );

    _messages.add(localMsg);
    notifyListeners();

    try {
      await _api.sendMessage(
        conversationId: _currentConversationId!,
        texto: texto.trim(),
      );
    } catch (e) {
      debugPrint('Erro ao enviar: $e');
      _errorMessage = 'Mensagem não enviada';
      notifyListeners();
    }
  }

  /// Sai da conversa: para de escutar socket.
  void closeConversation() {
    if (_currentConversationId != null) {
      _socket.leaveRoom(_currentConversationId!);
      _socket.offNewMessage();
    }
    _currentConversationId = null;
    _messages = [];
    _errorMessage = null;
  }

  /// Mock para desenvolvimento (enquanto backend não responde)
  List<MessageModel> _mockMessages(String currentUserId) {
    const outroId = 'outro_usuario';
    final now = DateTime.now();
    return [
      MessageModel(
        id: 'm1',
        senderId: outroId,
        senderName: 'Pessoa',
        senderAvatar: 'https://picsum.photos/seed/p/100',
        text: 'Oi! Vi seu pedido, posso ajudar 🙏',
        createdAt: now.subtract(const Duration(minutes: 32)),
        isMine: false,
      ),
      MessageModel(
        id: 'm2',
        senderId: currentUserId,
        senderName: 'Você',
        senderAvatar: '',
        text: 'Que ótimo! Muito obrigada 💛',
        createdAt: now.subtract(const Duration(minutes: 30)),
        isMine: true,
      ),
      MessageModel(
        id: 'm3',
        senderId: outroId,
        senderName: 'Pessoa',
        senderAvatar: 'https://picsum.photos/seed/p/100',
        text: 'Onde você mora? Posso passar aí amanhã.',
        createdAt: now.subtract(const Duration(minutes: 25)),
        isMine: false,
      ),
    ];
  }
}
