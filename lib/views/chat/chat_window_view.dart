import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../core/constants/colors.dart';
import '../../data/models/message_model.dart';
import '../../view_models/auth_view_model.dart';
import '../../view_models/chat_view_model.dart';

class ChatWindowView extends StatefulWidget {
  final String conversationId;
  final String nome;
  final String avatar;
  final bool online;

  const ChatWindowView({
    super.key,
    required this.conversationId,
    required this.nome,
    required this.avatar,
    this.online = false,
  });

  @override
  State<ChatWindowView> createState() => _ChatWindowViewState();
}

class _ChatWindowViewState extends State<ChatWindowView> {
  final TextEditingController _textController = TextEditingController();
  final ScrollController _scrollController = ScrollController();

  // Guarda referência para usar no dispose com segurança
  ChatViewModel? _chatViewModel;

  @override
  void initState() {
    super.initState();
    Future.microtask(() {
      if (!mounted) return;
      _chatViewModel = context.read<ChatViewModel>();
      final auth = context.read<AuthViewModel>();
      _chatViewModel!
          .openConversation(widget.conversationId, auth.user?.id ?? '');
    });
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    _chatViewModel = context.read<ChatViewModel>();
  }

  @override
  void dispose() {
    // Usa a referência salva, não o context (que pode estar inválido)
    _chatViewModel?.closeConversation();
    _textController.dispose();
    _scrollController.dispose();
    super.dispose();
  }

  void _scrollToBottom() {
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (_scrollController.hasClients) {
        _scrollController.animateTo(
          _scrollController.position.maxScrollExtent,
          duration: const Duration(milliseconds: 200),
          curve: Curves.easeOut,
        );
      }
    });
  }

  Future<void> _enviar() async {
    final texto = _textController.text.trim();
    if (texto.isEmpty) return;

    final user = context.read<AuthViewModel>().user;
    if (user == null) return;

    _textController.clear();

    await _chatViewModel?.sendMessage(
      texto: texto,
      userId: user.id,
      userName: user.nome,
      userAvatar: user.avatar,
    );

    _scrollToBottom();
  }

  String _formatHora(DateTime data) {
    return '${data.hour.toString().padLeft(2, '0')}:${data.minute.toString().padLeft(2, '0')}';
  }

  @override
  Widget build(BuildContext context) {
    final chat = context.watch<ChatViewModel>();

    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (_scrollController.hasClients) {
        _scrollController.jumpTo(_scrollController.position.maxScrollExtent);
      }
    });

    return Scaffold(
      backgroundColor: AppColors.cremeSuave,
      appBar: AppBar(
        backgroundColor: AppColors.vinho,
        elevation: 0,
        iconTheme: const IconThemeData(color: Colors.white),
        titleSpacing: 0,
        title: Row(
          children: [
            Stack(
              children: [
                CircleAvatar(
                  radius: 18,
                  backgroundImage: NetworkImage(widget.avatar),
                ),
                if (widget.online)
                  Positioned(
                    bottom: 0,
                    right: 0,
                    child: Container(
                      width: 10,
                      height: 10,
                      decoration: BoxDecoration(
                        color: const Color(0xFF4CAF50),
                        shape: BoxShape.circle,
                        border: Border.all(color: AppColors.vinho, width: 1.5),
                      ),
                    ),
                  ),
              ],
            ),
            const SizedBox(width: 12),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                mainAxisSize: MainAxisSize.min,
                children: [
                  Text(
                    widget.nome,
                    style: const TextStyle(
                      color: Colors.white,
                      fontWeight: FontWeight.bold,
                      fontSize: 15,
                    ),
                    overflow: TextOverflow.ellipsis,
                  ),
                  Text(
                    widget.online ? 'online agora' : 'offline',
                    style: TextStyle(
                      color: Colors.white.withOpacity(0.8),
                      fontSize: 11,
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
        actions: [
          IconButton(
            icon: const Icon(Icons.more_vert, color: Colors.white),
            onPressed: () {},
          ),
        ],
      ),
      body: Column(
        children: [
          Expanded(
            child: chat.isLoading
                ? const Center(
                    child: CircularProgressIndicator(color: AppColors.vinho))
                : chat.messages.isEmpty
                    ? const Center(
                        child: Text(
                          'Inicie a conversa 💛',
                          style: TextStyle(color: AppColors.cinzaTexto),
                        ),
                      )
                    : ListView.builder(
                        controller: _scrollController,
                        padding: const EdgeInsets.symmetric(
                            horizontal: 12, vertical: 16),
                        itemCount: chat.messages.length,
                        itemBuilder: (context, i) {
                          final msg = chat.messages[i];
                          return _Bubble(
                            message: msg,
                            hora: _formatHora(msg.createdAt),
                          );
                        },
                      ),
          ),
          Container(
            padding: const EdgeInsets.fromLTRB(12, 8, 12, 12),
            decoration: BoxDecoration(
              color: Colors.white,
              boxShadow: [
                BoxShadow(
                  color: Colors.black.withOpacity(0.04),
                  blurRadius: 8,
                  offset: const Offset(0, -2),
                ),
              ],
            ),
            child: SafeArea(
              top: false,
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.end,
                children: [
                  Expanded(
                    child: Container(
                      decoration: BoxDecoration(
                        color: AppColors.cremeSuave,
                        borderRadius: BorderRadius.circular(24),
                      ),
                      child: TextField(
                        controller: _textController,
                        maxLines: 4,
                        minLines: 1,
                        textCapitalization: TextCapitalization.sentences,
                        decoration: const InputDecoration(
                          hintText: 'Mandar mensagem...',
                          border: InputBorder.none,
                          contentPadding: EdgeInsets.symmetric(
                              horizontal: 16, vertical: 12),
                        ),
                        onSubmitted: (_) => _enviar(),
                      ),
                    ),
                  ),
                  const SizedBox(width: 8),
                  Container(
                    decoration: const BoxDecoration(
                      color: AppColors.vinho,
                      shape: BoxShape.circle,
                    ),
                    child: IconButton(
                      icon: const Icon(Icons.send, color: Colors.white),
                      onPressed: _enviar,
                    ),
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _Bubble extends StatelessWidget {
  final MessageModel message;
  final String hora;

  const _Bubble({required this.message, required this.hora});

  @override
  Widget build(BuildContext context) {
    final isMine = message.isMine;
    final bgColor = isMine ? AppColors.chatEnviado : AppColors.chatRecebido;
    final align = isMine ? Alignment.centerRight : Alignment.centerLeft;
    final borderRadius = BorderRadius.only(
      topLeft: const Radius.circular(16),
      topRight: const Radius.circular(16),
      bottomLeft: Radius.circular(isMine ? 16 : 4),
      bottomRight: Radius.circular(isMine ? 4 : 16),
    );

    return Container(
      margin: const EdgeInsets.only(bottom: 6),
      alignment: align,
      child: Container(
        constraints: BoxConstraints(
          maxWidth: MediaQuery.of(context).size.width * 0.75,
        ),
        padding: const EdgeInsets.fromLTRB(14, 10, 14, 6),
        decoration: BoxDecoration(
          color: bgColor,
          borderRadius: borderRadius,
        ),
        child: Column(
          crossAxisAlignment:
              isMine ? CrossAxisAlignment.end : CrossAxisAlignment.start,
          mainAxisSize: MainAxisSize.min,
          children: [
            Text(
              message.text,
              style: const TextStyle(
                color: AppColors.marromEscuro,
                fontSize: 14,
                height: 1.3,
              ),
            ),
            const SizedBox(height: 2),
            Text(
              hora,
              style: TextStyle(
                color: AppColors.marromEscuro.withOpacity(0.5),
                fontSize: 10,
              ),
            ),
          ],
        ),
      ),
    );
  }
}