import 'package:dio/dio.dart';
import 'token_service.dart';

class ApiService {
  late final Dio _dio;
  final TokenService _tokenService = TokenService();

  ApiService() {
    _dio = Dio(
      BaseOptions(
        baseUrl: 'https://anjos-urbanos-backend.onrender.com/api',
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

  // 🛡️ FUNÇÃO AUXILIAR: Evita o erro de tipagem String/int index
  String _handleError(DioException e, String defaultMessage) {
    final data = e.response?.data;
    if (data != null) {
      if (data is Map && data.containsKey('message')) {
        return data['message'] ?? defaultMessage;
      } else if (data is String) {
        return data; // Se o erro vier como texto puro do backend
      }
    }
    return defaultMessage;
  }

  // ---------- AUTH ----------
  Future<Response> login(String email, String senha) async {
    try {
      return await _dio.post('/auth/login',
          data: {'email': email, 'senha': senha});
    } on DioException catch (e) {
      throw _handleError(e, 'Erro ao conectar ao servidor');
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
      throw _handleError(e, 'Erro ao realizar cadastro');
    }
  }

  // ---------- POSTS ----------
  Future<Response> getAllPosts() async {
    try {
      return await _dio.get('/posts');
    } on DioException catch (e) {
      throw _handleError(e, 'Erro ao carregar o feed');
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
      throw _handleError(e, 'Erro ao publicar');
    }
  }

  Future<Response> toggleLike(String postId) async {
    try {
      return await _dio.put('/posts/$postId/like');
    } on DioException catch (e) {
      throw _handleError(e, 'Erro ao curtir');
    }
  }

  Future<Response> addComment(String postId, String texto) async {
    try {
      return await _dio.post('/posts/$postId/comments',
          data: {'texto': texto});
    } on DioException catch (e) {
      throw _handleError(e, 'Erro ao comentar');
    }
  }

  // ---------- MENSAGENS ----------
  Future<Response> getMessages(String conversationId) async {
    try {
      return await _dio.get('/messages/$conversationId');
    } on DioException catch (e) {
      throw _handleError(e, 'Erro ao carregar mensagens');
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
      throw _handleError(e, 'Erro ao enviar mensagem');
    }
  }

  Future<Response> getConversations() async {
    try {
      return await _dio.get('/messages/conversations');
    } on DioException catch (e) {
      throw _handleError(e, 'Erro ao carregar conversas');
    }
  }
}