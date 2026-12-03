import 'dart:io' show Platform;

import 'package:flutter/foundation.dart' show kIsWeb;

class ApiConfig {
  // Emulador Android acessa o PC pelo IP especial 10.0.2.2.
  // Desktop e simulador iOS usam localhost.
  // Celular físico: trocar manualmente pelo IP do PC na rede.
  static String get baseUrl {
    if (!kIsWeb && Platform.isAndroid) return 'http://10.0.2.2:8080';
    return 'http://localhost:8080';
  }

  // A API exige o objeto "usuario" no PUT, mas o ignora ao atualizar.
  static const String usuarioPlaceholderEmail =
      'sem-alteracao@consultorio.local';
  static const String usuarioPlaceholderSenha = 'nao-usada';
}
