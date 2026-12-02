import 'package:flutter/foundation.dart';

import '../core/api_client.dart';
import '../core/api_exception.dart';
import '../models/usuario.dart';

class AuthViewModel extends ChangeNotifier {
  final ApiClient _api;
  final void Function()? onSessionExpired;

  AuthViewModel(this._api, {this.onSessionExpired}) {
    _api.onUnauthorized = () {
      onSessionExpired?.call();
      logout();
    };
  }

  bool isAuthenticated = false;
  bool isLoading = false;
  String? errorMessage;
  Usuario? usuario;

  Future<bool> login(String email, String senha) async {
    isLoading = true;
    errorMessage = null;
    notifyListeners();

    _api.setCredentials(email, senha);
    try {
      final response = await _api.get('/usuario/me');
      if (response is! Map<String, dynamic>) {
        throw const FormatException('Resposta de perfil inválida.');
      }
      usuario = Usuario.fromJson(response);
      isAuthenticated = true;
      isLoading = false;
      notifyListeners();
      return true;
    } on ApiException catch (e) {
      _api.clearCredentials();
      usuario = null;
      errorMessage = e.statusCode == 401
          ? 'E-mail ou senha incorretos.'
          : e.message;
      isLoading = false;
      notifyListeners();
      return false;
    } on FormatException {
      _api.clearCredentials();
      usuario = null;
      errorMessage = 'A API retornou um perfil de usuário inválido.';
      isLoading = false;
      notifyListeners();
      return false;
    }
  }

  void logout() {
    _api.clearCredentials();
    isAuthenticated = false;
    isLoading = false;
    errorMessage = null;
    usuario = null;
    notifyListeners();
  }
}
