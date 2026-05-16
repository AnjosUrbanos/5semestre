import 'package:dio/dio.dart';
import 'token_service.dart';

class ApiService {
  late final Dio _dio;
  final TokenService _tokenService = TokenService();

  ApiService() {
    _dio = Dio(
      BaseOptions(
        baseUrl: 'http://10.0.2.2:5000/api',
        connectTimeout: const Duration(seconds: 10),
        receiveTimeout: const Duration(seconds: 10),
        contentType: 'application/json; charset=utf-8',
        responseType: ResponseType.json,
        headers: {'Accept': 'application/json; charset=utf-8'},
      ),
    );

    _dio.interceptors.add(
      InterceptorsWrapper(
        onRequest: (options, handler) async {
          final token = await _tokenService.getToken();
          if (token != null && token.isNotEmpty) {
            options.headers['Authorization'] = 'Bearer $token';
          }
          handler.next(options);
        },
        onError: (e, handler) async {
          if (e.response?.statusCode == 401) {
            await _tokenService.clearSession();
          }
          handler.next(e);
        },
      ),
    );
  }

  // ---------- AUTH ----------
  Future<Response> login(String email, String senha) async {
    try {
      return await _dio.post('/auth/login',
          data: {'email': email, 'senha': senha});
    } on DioException catch (e) {
      throw e.response?.data['message'] ?? 'Erro ao conectar ao servidor';
    }
  }

  Future<Response> register(
      String nome, String email, String senha, String cidade) async {
    try {
      return await _dio.post('/auth/register', data: {
        'nome': nome,
        'email': email,
        'senha': senha,
        'cidade': cidade,
      });
    } on DioException catch (e) {
      throw e.response?.data['message'] ?? 'Erro ao realizar cadastro';
    }
  }

  // ---------- POSTS ----------
  Future<Response> getAllPosts() async {
    try {
      return await _dio.get('/posts');
    } on DioException catch (e) {
      throw e.response?.data['message'] ?? 'Erro ao carregar o feed';
    }
  }

  Future<Response> createPost({
    required String mensagem,
    required List<String> tags,
    required String type,
  }) async {
    try {
      return await _dio.post('/posts',
          data: {'mensagem': mensagem, 'tags': tags, 'type': type});
    } on DioException catch (e) {
      throw e.response?.data['message'] ?? 'Erro ao publicar';
    }
  }

  Future<Response> toggleLike(String postId) async {
    try {
      return await _dio.put('/posts/$postId/like');
    } on DioException catch (e) {
      throw e.response?.data['message'] ?? 'Erro ao curtir';
    }
  }

  Future<Response> addComment(String postId, String texto) async {
    try {
      return await _dio.post('/posts/$postId/comments',
          data: {'texto': texto});
    } on DioException catch (e) {
      throw e.response?.data['message'] ?? 'Erro ao comentar';
    }
  }

  // ---------- MENSAGENS ----------
  Future<Response> getMessages(String conversationId) async {
    try {
      return await _dio.get('/messages/$conversationId');
    } on DioException catch (e) {
      throw e.response?.data['message'] ?? 'Erro ao carregar mensagens';
    }
  }

  Future<Response> sendMessage({
    required String conversationId,
    required String texto,
  }) async {
    try {
      return await _dio.post('/messages', data: {
        'conversationId': conversationId,
        'texto': texto,
      });
    } on DioException catch (e) {
      throw e.response?.data['message'] ?? 'Erro ao enviar mensagem';
    }
  }

  Future<Response> getConversations() async {
    try {
      return await _dio.get('/messages/conversations');
    } on DioException catch (e) {
      throw e.response?.data['message'] ?? 'Erro ao carregar conversas';
    }
  }
}