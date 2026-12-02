class Validators {
  static String? nome(String? v) {
    if (v == null || v.trim().isEmpty) return 'Nome é obrigatório.';
    if (v.trim().length > 255) {
      return 'Nome deve ter no máximo 255 caracteres.';
    }
    return null;
  }

  static String? cpf(String? v) {
    final digits = (v ?? '').replaceAll(RegExp(r'\D'), '');
    if (digits.isEmpty) return 'CPF é obrigatório.';
    if (digits.length != 11) {
      return 'CPF inválido. Deve conter 11 dígitos.';
    }
    return null;
  }

  static String? telefoneOpcional(String? v) {
    if (v == null || v.trim().isEmpty) return null;
    if (!RegExp(r'^\(\d{2}\) \d{5}-\d{4}$').hasMatch(v.trim())) {
      return 'Use o formato (XX) XXXXX-XXXX.';
    }
    return null;
  }

  static String? crm(String? v) {
    if (v == null || v.trim().isEmpty) return 'CRM é obrigatório.';
    if (!RegExp(r'^\d{4,6}$').hasMatch(v.trim())) {
      return 'CRM deve ter de 4 a 6 dígitos.';
    }
    return null;
  }

  static String? email(String? v) {
    if (v == null || v.trim().isEmpty) return 'E-mail é obrigatório.';
    if (!RegExp(r'^[^@\s]+@[^@\s]+\.[^@\s]+$').hasMatch(v.trim())) {
      return 'E-mail inválido.';
    }
    return null;
  }

  static String? senha(String? v) {
    if (v == null || v.isEmpty) return 'Senha é obrigatória.';
    if (v.length < 6 || v.length > 100) {
      return 'Senha deve ter entre 6 e 100 caracteres.';
    }
    return null;
  }

  // Login usa a senha já cadastrada no servidor (inclusive a do ADMIN,
  // que vem do .env e pode ter menos de 6 caracteres).
  static String? senhaLogin(String? v) {
    if (v == null || v.isEmpty) return 'Senha é obrigatória.';
    return null;
  }

  static String? opcionalMax(String? v, int max, String campo) {
    if (v != null && v.trim().length > max) {
      return '$campo deve ter no máximo $max caracteres.';
    }
    return null;
  }
}
