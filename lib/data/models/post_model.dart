class CommentModel {
  final String id;
  final String nome;
  final String avatar;
  final String texto;
  final DateTime createdAt;

  CommentModel({
    required this.id,
    required this.nome,
    required this.avatar,
    required this.texto,
    required this.createdAt,
  });

  factory CommentModel.fromJson(Map<String, dynamic> json) {
    return CommentModel(
      id: json['_id'] ?? '',
      nome: json['nome'] ?? 'Anônimo',
      avatar: json['avatar'] ?? 'https://picsum.photos/seed/default/200/200',
      texto: json['texto'] ?? '',
      createdAt: DateTime.tryParse(json['createdAt'] ?? '') ?? DateTime.now(),
    );
  }
}

class PostModel {
  final String id;
  final String autorId;
  final String nome;
  final String avatar;
  final String cidade;
  final String mensagem;
  final List<String> tags;
  final String type;
  final List<String> likes;
  final List<CommentModel> comments;
  final DateTime createdAt;

  PostModel({
    required this.id,
    required this.autorId,
    required this.nome,
    required this.avatar,
    required this.cidade,
    required this.mensagem,
    required this.tags,
    required this.type,
    required this.likes,
    required this.comments,
    required this.createdAt,
  });

  int get likeCount => likes.length;
  int get commentCount => comments.length;

  factory PostModel.fromJson(Map<String, dynamic> json) {
    return PostModel(
      id: json['_id'] ?? '',
      autorId: json['autorId'] ?? json['autor'] ?? '',
      nome: json['nome'] ?? 'Usuário',
      avatar: json['avatar'] ?? 'https://picsum.photos/seed/default/200/200',
      cidade: json['cidade'] ?? 'Local não informado',
      mensagem: json['mensagem'] ?? json['descricao'] ?? '',
      tags: List<String>.from(json['tags'] ?? []),
      type: json['type'] ?? json['tipo'] ?? 'pedido',
      likes: List<String>.from(json['likes'] ?? []),
      comments: (json['comments'] as List?)
              ?.map((c) => CommentModel.fromJson(c))
              .toList() ??
          [],
      createdAt: DateTime.tryParse(json['createdAt'] ?? '') ?? DateTime.now(),
    );
  }

  PostModel copyWith({
    List<String>? likes,
    List<CommentModel>? comments,
  }) {
    return PostModel(
      id: id,
      autorId: autorId,
      nome: nome,
      avatar: avatar,
      cidade: cidade,
      mensagem: mensagem,
      tags: tags,
      type: type,
      likes: likes ?? this.likes,
      comments: comments ?? this.comments,
      createdAt: createdAt,
    );
  }
}