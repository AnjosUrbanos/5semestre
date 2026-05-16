import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../core/constants/colors.dart';
import '../../data/models/post_model.dart';
import '../../view_models/auth_view_model.dart';
import '../../view_models/feed_view_model.dart';

class _Notif {
  final String texto;
  final String avatar;
  final IconData icone;
  final Color iconeColor;
  final DateTime data;

  _Notif({
    required this.texto,
    required this.avatar,
    required this.icone,
    required this.iconeColor,
    required this.data,
  });
}

class NotificationsView extends StatelessWidget {
  const NotificationsView({super.key});

  String _tempoRelativo(DateTime data) {
    final diff = DateTime.now().difference(data);
    if (diff.inMinutes < 1) return 'agora';
    if (diff.inMinutes < 60) return 'há ${diff.inMinutes}min';
    if (diff.inHours < 24) return 'há ${diff.inHours}h';
    if (diff.inDays == 1) return 'ontem';
    if (diff.inDays < 7) return 'há ${diff.inDays} dias';
    return '${data.day}/${data.month}';
  }

  List<_Notif> _gerarNotificacoes(BuildContext context) {
    final feed = context.watch<FeedViewModel>();
    final auth = context.read<AuthViewModel>();
    final myId = auth.user?.id ?? '';
    final myName = auth.user?.nome ?? '';

    // Encontra os posts feitos pela usuária logada
    final meusPosts = feed.posts.where((p) {
      return p.autorId == myId || p.nome == myName;
    }).toList();

    final List<_Notif> items = [];

    for (final post in meusPosts) {
      // Notificação de curtidas
      if (post.likes.isNotEmpty) {
        final qtd = post.likes.length;
        items.add(_Notif(
          texto: qtd == 1
              ? '1 pessoa curtiu seu post: "${_preview(post.mensagem)}"'
              : '$qtd pessoas curtiram seu post: "${_preview(post.mensagem)}"',
          avatar: post.avatar,
          icone: Icons.favorite,
          iconeColor: AppColors.terracota,
          data: post.createdAt,
        ));
      }

      // Uma notificação para cada comentário
      for (final c in post.comments) {
        items.add(_Notif(
          texto: '${c.nome} comentou: "${_preview(c.texto)}"',
          avatar: c.avatar,
          icone: Icons.chat_bubble,
          iconeColor: AppColors.mentaEscuro,
          data: c.createdAt,
        ));
      }
    }

    // Ordena por data (mais recente primeiro)
    items.sort((a, b) => b.data.compareTo(a.data));
    return items;
  }

  String _preview(String texto) {
    if (texto.length <= 40) return texto;
    return '${texto.substring(0, 40)}...';
  }

  @override
  Widget build(BuildContext context) {
    final notifs = _gerarNotificacoes(context);

    return Scaffold(
      backgroundColor: AppColors.cremeSuave,
      appBar: AppBar(
        backgroundColor: AppColors.vinho,
        elevation: 0,
        iconTheme: const IconThemeData(color: Colors.white),
        title: const Text(
          'Notificações',
          style: TextStyle(color: Colors.white, fontWeight: FontWeight.bold),
        ),
      ),
      body: notifs.isEmpty
          ? Center(
              child: Padding(
                padding: const EdgeInsets.all(32),
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: const [
                    Icon(Icons.notifications_off_outlined,
                        size: 64, color: AppColors.cinzaTexto),
                    SizedBox(height: 16),
                    Text(
                      'Nenhuma notificação ainda',
                      style: TextStyle(
                        color: AppColors.marromEscuro,
                        fontSize: 16,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                    SizedBox(height: 8),
                    Text(
                      'Quando alguém curtir ou comentar nos seus posts, você verá aqui.',
                      textAlign: TextAlign.center,
                      style: TextStyle(color: AppColors.cinzaTexto, fontSize: 13),
                    ),
                  ],
                ),
              ),
            )
          : ListView.builder(
              padding: const EdgeInsets.symmetric(vertical: 8),
              itemCount: notifs.length,
              itemBuilder: (context, index) {
                final n = notifs[index];
                final recente =
                    DateTime.now().difference(n.data).inHours < 24;

                return Container(
                  color: recente
                      ? AppColors.terracotaClaro
                      : Colors.transparent,
                  padding: const EdgeInsets.symmetric(
                      horizontal: 16, vertical: 14),
                  child: Row(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Stack(
                        children: [
                          CircleAvatar(
                            radius: 24,
                            backgroundImage: NetworkImage(n.avatar),
                          ),
                          Positioned(
                            bottom: 0,
                            right: 0,
                            child: Container(
                              padding: const EdgeInsets.all(4),
                              decoration: BoxDecoration(
                                color: Colors.white,
                                shape: BoxShape.circle,
                                border: Border.all(
                                    color: AppColors.cremeSuave),
                              ),
                              child: Icon(n.icone,
                                  size: 12, color: n.iconeColor),
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(width: 14),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              n.texto,
                              style: TextStyle(
                                color: AppColors.marromEscuro,
                                fontSize: 14,
                                height: 1.4,
                                fontWeight: recente
                                    ? FontWeight.w600
                                    : FontWeight.normal,
                              ),
                            ),
                            const SizedBox(height: 4),
                            Text(
                              _tempoRelativo(n.data),
                              style: const TextStyle(
                                color: AppColors.cinzaTexto,
                                fontSize: 12,
                              ),
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),
                );
              },
            ),
    );
  }
}