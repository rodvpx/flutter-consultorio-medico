import 'dart:async';
import 'dart:convert';

import 'package:http/http.dart' as http;

import 'api_config.dart';
import 'api_exception.dart';

class ApiClient {
  String? _authHeader;
  void Function()? onUnauthorized; // definido pelo AuthViewModel

  void setCredentials(String email, String senha) {
    final raw = base64.encode(utf8.encode('$email:$senha'));
    _authHeader = 'Basic $raw';
  }

  void clearCredentials() => _authHeader = null;

  Map<String, String> get _headers {
    final headers = {'Content-Type': 'application/json; charset=UTF-8'};
    if (_authHeader != null) headers['Authorization'] = _authHeader!;
    return headers;
  }

  Uri _uri(String path) => Uri.parse('${ApiConfig.baseUrl}$path');

  Future<dynamic> get(String path) =>
      _send(() => http.get(_uri(path), headers: _headers));

  Future<dynamic> post(String path, Object body) => _send(
    () => http.post(_uri(path), headers: _headers, body: jsonEncode(body)),
  );

  Future<dynamic> put(String path, Object body) => _send(
    () => http.put(_uri(path), headers: _headers, body: jsonEncode(body)),
  );

  Future<dynamic> delete(String path) =>
      _send(() => http.delete(_uri(path), headers: _headers));

  Future<dynamic> _send(Future<http.Response> Function() request) async {
    try {
      final response = await request().timeout(const Duration(seconds: 10));
      return _handle(response);
    } on TimeoutException {
      throw ApiException('Tempo esgotado. Verifique se a API está no ar.');
    } on http.ClientException {
      throw ApiException('Não foi possível conectar ao servidor.');
    }
  }

  dynamic _handle(http.Response response) {
    final code = response.statusCode;
    final text = utf8.decode(response.bodyBytes);

    if (code >= 200 && code < 300) {
      return text.isEmpty ? null : jsonDecode(text);
    }

    if (code == 401) onUnauthorized?.call();

    // 401 e 403 usam a mensagem amigável do app, independente do corpo da API.
    if (code == 401 || code == 403) {
      throw ApiException(_defaultMessage(code), statusCode: code);
    }

    String message = _defaultMessage(code);
    Map<String, String> fields = {};
    if (text.isNotEmpty) {
      try {
        final json = jsonDecode(text) as Map<String, dynamic>;
        message = (json['mensagem'] as String?) ?? message;
        final campos = json['campos'];
        if (campos is Map) {
          fields = campos.map((k, v) => MapEntry(k.toString(), v.toString()));
        }
      } catch (_) {
        // Corpo não era JSON no formato esperado; mantém a mensagem padrão.
      }
    }
    throw ApiException(message, statusCode: code, fieldErrors: fields);
  }

  String _defaultMessage(int code) {
    switch (code) {
      case 401:
        return 'Sessão inválida. Faça login novamente.';
      case 403:
        return 'Seu usuário não tem permissão para esta ação.';
      case 404:
        return 'Registro não encontrado.';
      case 409:
        return 'Já existe um registro com estes dados.';
      default:
        return code >= 500
            ? 'Erro no servidor. Tente novamente.'
            : 'Não foi possível concluir a operação.';
    }
  }
}
