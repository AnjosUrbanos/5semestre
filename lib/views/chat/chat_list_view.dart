import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../core/constants/colors.dart';
import '../../view_models/auth_view_model.dart';
import '../../view_models/feed_view_model.dart';
import 'chat_window_view.dart';

class _Conversa {
  final String id;
  final String nome;
  final String avatar;

  _Conversa({
    required this.id,
    required this.nome,
    required this.avatar,
  });
}

class ChatListView extends StatefulWidget {
  const ChatListView({super.key});

  @override
  State<ChatListView> createState() => _ChatListViewState();
}

class _ChatListViewState extends State<ChatListView> {
  final TextEditingController _searchController = TextEditingController();
  String _busca = '';

  List<_Conversa> _gerarConversas(BuildContext context) {
    final feed = context.watch<FeedViewModel>();
    final auth = context.read<AuthViewModel>();
    final myId = auth.user?.id ?? '';
    final myName = auth.user?.nome ?? '';

    // Pega pessoas únicas do feed (excluindo a própria usuária)
    final Map<String, _Conversa> unicos = {};

    for (final post in feed.posts) {
      final isMe = post.autorId == myId || post.nome == myName;
      if (isMe) continue;
      if (unicos.containsKey(post.nome)) continue;

      final id = post.autorId.isNotEmpty
          ? post.autorId
          : 'user_${post.nome.hashCode}';

      unicos[post.nome] = _Conversa(
        id: id,
        nome: post.nome,
        avatar: post.avatar,
      );
    }

    final lista = unicos.values.toList();
    lista.sort((a, b) => a.nome.compareTo(b.nome));
    return lista;
  }

  void _abrirConversa(_Conversa c) {
    Navigator.push(
      context,
      MaterialPageRoute(
        builder: (_) => ChatWindowView(
          conversationId: c.id,
          nome: c.nome,
          avatar: c.avatar,
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final todas = _gerarConversas(context);
    final filtradas = _busca.isEmpty
        ? todas
        : todas
            .where((c) =>
                c.nome.toLowerCase().contains(_busca.toLowerCase()))
            .toList();

    return Scaffold(
      backgroundColor: AppColors.cremeSuave,
      appBar: AppBar(
        backgroundColor: AppColors.vinho,
        elevation: 0,
        iconTheme: const IconThemeData(color: Colors.white),
        title: const Text(
          'Mensagens',
          style: TextStyle(color: Colors.white, fontWeight: FontWeight.bold),
        ),
      ),
      body: Column(
        children: [
          Container(
            padding: const EdgeInsets.fromLTRB(16, 12, 16, 8),
            color: Colors.white,
            child: TextField(
              controller: _searchController,
              onChanged: (v) => setState(() => _busca = v),
              decoration: InputDecoration(
                hintText: 'Buscar por nome...',
                prefixIcon: const Icon(Icons.search,
                    color: AppColors.cinzaTexto, size: 20),
                filled: true,
                fillColor: AppColors.cremeSuave,
                contentPadding:
                    const EdgeInsets.symmetric(vertical: 0, horizontal: 12),
                border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(24),
                  borderSide: BorderSide.none,
                ),
              ),
            ),
          ),
          const Divider(height: 1, color: AppColors.cinzaBorda),
          Expanded(
            child: filtradas.isEmpty
                ? Center(
                    child: Padding(
                      padding: const EdgeInsets.all(32),
                      child: Column(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: const [
                          Icon(Icons.forum_outlined,
                              size: 56, color: AppColors.cinzaTexto),
                          SizedBox(height: 16),
                          Text(
                            'Nenhuma conversa disponível',
                            style: TextStyle(
                              color: AppColors.marromEscuro,
                              fontSize: 16,
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                          SizedBox(height: 8),
                          Text(
                            'Veja o feed para encontrar pessoas e iniciar conversas.',
                            textAlign: TextAlign.center,
                            style: TextStyle(
                                color: AppColors.cinzaTexto, fontSize: 13),
                          ),
                        ],
                      ),
                    ),
                  )
                : ListView.separated(
                    itemCount: filtradas.length,
                    separatorBuilder: (_, __) => const Divider(
                      height: 1,
                      indent: 80,
                      color: AppColors.cinzaBorda,
                    ),
                    itemBuilder: (context, i) {
                      final c = filtradas[i];
                      return InkWell(
                        onTap: () => _abrirConversa(c),
                        child: Padding(
                          padding: const EdgeInsets.symmetric(
                              horizontal: 16, vertical: 14),
                          child: Row(
                            children: [
                              CircleAvatar(
                                radius: 26,
                                backgroundImage: NetworkImage(c.avatar),
                              ),
                              const SizedBox(width: 14),
                              Expanded(
                                child: Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    Text(
                                      c.nome,
                                      style: const TextStyle(
                                        fontWeight: FontWeight.bold,
                                        fontSize: 15,
                                        color: AppColors.marromEscuro,
                                      ),
                                    ),
                                    const SizedBox(height: 3),
                                    const Text(
                                      'Toque para conversar',
                                      style: TextStyle(
                                        fontSize: 13,
                                        color: AppColors.cinzaTexto,
                                      ),
                                    ),
                                  ],
                                ),
                              ),
                              const Icon(Icons.chevron_right,
                                  color: AppColors.cinzaTexto),
                            ],
                          ),
                        ),
                      );
                    },
                  ),
          ),
        ],
      ),
    );
  }
}