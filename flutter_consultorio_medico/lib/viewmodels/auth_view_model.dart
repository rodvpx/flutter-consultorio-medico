import 'package:flutter/foundation.dart';

import '../core/api_client.dart';
import '../core/api_exception.dart';

class AuthViewModel extends ChangeNotifier {
  final ApiClient _api;

  AuthViewModel(this._api) {
    _api.onUnauthorized = logout; // 401 em qualquer chamada derruba a sessão
  }

  bool isAuthenticated = false;
  bool isLoading = false;
  String? errorMessage;
  String? email;

  Future<bool> login(String email, String senha) async {
    isLoading = true;
    errorMessage = null;
    notifyListeners();

    _api.setCredentials(email, senha);
    try {
      // Não existe rota de login. Esta listagem é liberada a qualquer
      // usuário autenticado, então serve para validar as credenciais.
      await _api.get('/medico/busca/all');
      this.email = email;
      isAuthenticated = true;
      isLoading = false;
      notifyListeners();
      return true;
    } on ApiException catch (e) {
      _api.clearCredentials();
      errorMessage = e.statusCode == 401
          ? 'E-mail ou senha incorretos.'
          : e.message;
      isLoading = false;
      notifyListeners();
      return false;
    }
  }

  void logout() {
    _api.clearCredentials();
    if (!isAuthenticated) return;
    isAuthenticated = false;
    email = null;
    notifyListeners();
  }
}
