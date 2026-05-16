import 'package:flutter/material.dart';
import '../data/models/user_model.dart';
import '../data/services/api_service.dart';
import '../data/services/socket_service.dart';
import '../data/services/token_service.dart';

class AuthViewModel extends ChangeNotifier {
  final ApiService _apiService = ApiService();
  final TokenService _tokenService = TokenService();
  final SocketService _socketService = SocketService();

  UserModel? _user;
  bool _isLoading = false;
  String? _errorMessage;

  UserModel? get user => _user;
  bool get isLoading => _isLoading;
  String? get errorMessage => _errorMessage;
  bool get isLoggedIn => _user != null;

  Future<bool> tryAutoLogin() async {
    final user = await _tokenService.getUser();
    if (user != null && user.token.isNotEmpty) {
      _user = user;
      _socketService.connect(user.id);
      notifyListeners();
      return true;
    }
    return false;
  }

  Future<bool> login(String email, String senha) async {
    _isLoading = true;
    _errorMessage = null;
    notifyListeners();

    try {
      final response = await _apiService.login(email, senha);
      if (response.statusCode == 200 || response.statusCode == 201) {
        _user = UserModel.fromJson(response.data, response.data['token']);
        await _tokenService.saveSession(token: _user!.token, user: _user!);
        _socketService.connect(_user!.id);
        _isLoading = false;
        notifyListeners();
        return true;
      }
    } catch (e) {
      _errorMessage = e.toString();
    }

    _isLoading = false;
    notifyListeners();
    return false;
  }

  Future<bool> register(
      String nome, String email, String senha, String cidade) async {
    _isLoading = true;
    _errorMessage = null;
    notifyListeners();

    try {
      final response = await _apiService.register(nome, email, senha, cidade);
      if (response.statusCode == 201 || response.statusCode == 200) {
        _user = UserModel.fromJson(response.data, response.data['token']);
        await _tokenService.saveSession(token: _user!.token, user: _user!);
        _socketService.connect(_user!.id);
        _isLoading = false;
        notifyListeners();
        return true;
      }
    } catch (e) {
      _errorMessage = e.toString();
    }

    _isLoading = false;
    notifyListeners();
    return false;
  }

  Future<void> logout() async {
    _socketService.disconnect();
    await _tokenService.clearSession();
    _user = null;
    _errorMessage = null;
    notifyListeners();
  }
}