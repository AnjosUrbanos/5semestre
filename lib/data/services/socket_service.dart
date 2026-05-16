import 'package:flutter/foundation.dart';
import 'package:socket_io_client/socket_io_client.dart' as IO;

class SocketService {
  // Singleton — uma única instância pro app inteiro
  static final SocketService _instance = SocketService._internal();
  factory SocketService() => _instance;
  SocketService._internal();

  IO.Socket? _socket;
  bool get isConnected => _socket?.connected ?? false;

  /// Conecta o socket assim que o usuário loga.
  void connect(String userId) {
    if (_socket?.connected ?? false) return;

    _socket = IO.io(
      'http://10.0.2.2:5000', // mesmo IP do baseUrl da API (emulador android)
      IO.OptionBuilder()
          .setTransports(['websocket'])
          .enableAutoConnect()
          .setQuery({'userId': userId})
          .build(),
    );

    _socket!.onConnect((_) => debugPrint('🟢 Socket conectado'));
    _socket!.onDisconnect((_) => debugPrint('🔴 Socket desconectado'));
    _socket!.onConnectError((data) => debugPrint('⚠️ Socket erro: $data'));
  }

  void joinRoom(String roomId) {
    _socket?.emit('joinRoom', roomId);
    debugPrint('📥 Entrou na sala: $roomId');
  }

  void leaveRoom(String roomId) {
    _socket?.emit('leaveRoom', roomId);
  }

  /// Registra um listener para novas mensagens.
  /// Lembre de chamar offNewMessage() quando sair da tela.
  void onNewMessage(Function(dynamic data) callback) {
    _socket?.off('newMessage');
    _socket?.on('newMessage', callback);
  }

  void offNewMessage() {
    _socket?.off('newMessage');
  }

  void disconnect() {
    _socket?.disconnect();
    _socket?.dispose();
    _socket = null;
  }
}