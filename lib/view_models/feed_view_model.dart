import 'package:flutter/material.dart';
import '../data/models/post_model.dart';
import '../data/services/api_service.dart';

class FeedViewModel extends ChangeNotifier {
  final ApiService _apiService = ApiService();

  List<PostModel> _allPosts = [];
  bool _isLoading = false;
  String? _errorMessage;

  String _filterType = 'todos';
  String _filterCategory = 'todas';
  String _searchText = '';

  bool get isLoading => _isLoading;
  String? get errorMessage => _errorMessage;
  String get filterType => _filterType;
  String get filterCategory => _filterCategory;

  List<PostModel> get posts {
    return _allPosts.where((post) {
      if (_filterType != 'todos' && post.type != _filterType) return false;
      if (_filterCategory != 'todas' &&
          !post.tags.any((t) =>
              t.toLowerCase() == _filterCategory.toLowerCase())) {
        return false;
      }
      if (_searchText.isNotEmpty) {
        final search = _searchText.toLowerCase();
        if (!post.mensagem.toLowerCase().contains(search) &&
            !post.cidade.toLowerCase().contains(search) &&
            !post.nome.toLowerCase().contains(search)) {
          return false;
        }
      }
      return true;
    }).toList();
  }

  Future<void> fetchPosts() async {
    _isLoading = true;
    _errorMessage = null;
    notifyListeners();

    try {
      final response = await _apiService.getAllPosts();
      if (response.statusCode == 200) {
        final List<dynamic> data = response.data;
        _allPosts = data.map((json) => PostModel.fromJson(json)).toList();
      }
    } catch (e) {
      _errorMessage = "Não foi possível carregar o feed.";
      debugPrint("FeedViewModel erro: $e");
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  Future<bool> createPost({
    required String mensagem,
    required List<String> tags,
    required String type,
  }) async {
    try {
      final response = await _apiService.createPost(
        mensagem: mensagem,
        tags: tags,
        type: type,
      );
      if (response.statusCode == 201 || response.statusCode == 200) {
        await fetchPosts();
        return true;
      }
    } catch (e) {
      _errorMessage = e.toString();
      notifyListeners();
    }
    return false;
  }

  /// Curte/descurte um post com atualização otimista
  Future<void> toggleLike(String postId, String currentUserId) async {
    final index = _allPosts.indexWhere((p) => p.id == postId);
    if (index == -1) return;

    final post = _allPosts[index];
    final wasLiked = post.likes.contains(currentUserId);

    final newLikes = List<String>.from(post.likes);
    if (wasLiked) {
      newLikes.remove(currentUserId);
    } else {
      newLikes.add(currentUserId);
    }
    _allPosts[index] = post.copyWith(likes: newLikes);
    notifyListeners();

    try {
      await _apiService.toggleLike(postId);
    } catch (e) {
      debugPrint('Erro ao curtir: $e');
    }
  }

  /// Adiciona um comentário com atualização otimista
  Future<bool> addComment({
    required String postId,
    required String texto,
    required String userName,
    required String userAvatar,
  }) async {
    if (texto.trim().isEmpty) return false;

    final index = _allPosts.indexWhere((p) => p.id == postId);
    if (index == -1) return false;

    final post = _allPosts[index];

    final newComment = CommentModel(
      id: 'local_${DateTime.now().millisecondsSinceEpoch}',
      nome: userName,
      avatar: userAvatar,
      texto: texto.trim(),
      createdAt: DateTime.now(),
    );
    final newComments = [...post.comments, newComment];
    _allPosts[index] = post.copyWith(comments: newComments);
    notifyListeners();

    try {
      await _apiService.addComment(postId, texto.trim());
      return true;
    } catch (e) {
      debugPrint('Erro ao comentar: $e');
      return false;
    }
  }

  void clear() {
    _allPosts = [];
    _filterType = 'todos';
    _filterCategory = 'todas';
    _searchText = '';
    notifyListeners();
  }

  void setFilterType(String type) {
    _filterType = type;
    notifyListeners();
  }

  void setFilterCategory(String category) {
    _filterCategory = category;
    notifyListeners();
  }

  void setSearchText(String text) {
    _searchText = text;
    notifyListeners();
  }

  void clearFilters() {
    _filterType = 'todos';
    _filterCategory = 'todas';
    _searchText = '';
    notifyListeners();
  }
}