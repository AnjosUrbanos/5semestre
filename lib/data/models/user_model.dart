class UserModel {
  final String id;
  final String nome;
  final String email;
  final String cidade;
  final String avatar;
  final String token;

  UserModel({
    required this.id,
    required this.nome,
    required this.email,
    required this.cidade,
    required this.avatar,
    required this.token,
  });

  // Vem do backend (resposta de login/cadastro)
  factory UserModel.fromJson(Map<String, dynamic> json, String token) {
    return UserModel(
      id: json['_id'] ?? '',
      nome: json['nome'] ?? '',
      email: json['email'] ?? '',
      cidade: json['cidade'] ?? '',
      avatar: json['avatar'] ?? 'https://picsum.photos/seed/default/200/200',
      token: token,
    );
  }

  // Para salvar no SharedPreferences
  Map<String, dynamic> toJson() => {
        'id': id,
        'nome': nome,
        'email': email,
        'cidade': cidade,
        'avatar': avatar,
        'token': token,
      };

  // Para reler do SharedPreferences
  factory UserModel.fromStorage(Map<String, dynamic> data) {
    return UserModel(
      id: data['id'] ?? '',
      nome: data['nome'] ?? '',
      email: data['email'] ?? '',
      cidade: data['cidade'] ?? '',
      avatar: data['avatar'] ?? '',
      token: data['token'] ?? '',
    );
  }
}