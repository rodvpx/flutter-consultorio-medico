enum Papel {
  admin('ADMIN', 'Administrador'),
  recepcionista('RECEPCIONISTA', 'Recepcionista'),
  medico('MEDICO', 'Médico'),
  paciente('PACIENTE', 'Paciente');

  final String apiValue;
  final String label;

  const Papel(this.apiValue, this.label);

  static Papel fromApi(String value) {
    return Papel.values.firstWhere(
      (papel) => papel.apiValue == value,
      orElse: () => throw FormatException('Papel não suportado: $value'),
    );
  }

  bool get podeListarPacientes =>
      this == Papel.admin ||
      this == Papel.recepcionista ||
      this == Papel.medico;

  bool get podeCriarOuEditarPacientes =>
      this == Papel.admin || this == Papel.recepcionista;

  bool get podeExcluirPacientes => this == Papel.admin;

  bool get podeGerenciarMedicos => this == Papel.admin;

  bool get podeGerenciarRecepcionistas => this == Papel.admin;

  bool get podeListarConsultas =>
      this == Papel.admin ||
      this == Papel.recepcionista ||
      this == Papel.medico ||
      this == Papel.paciente;

  bool get podeGerenciarConsultas =>
      this == Papel.admin || this == Papel.recepcionista;
}

class Usuario {
  final String id;
  final String email;
  final Papel papel;
  final String? nome;
  final String? perfilId;

  const Usuario({
    required this.id,
    required this.email,
    required this.papel,
    this.nome,
    this.perfilId,
  });

  factory Usuario.fromJson(Map<String, dynamic> json) {
    final id = json['id'];
    final email = json['email'];
    final papel = json['papel'];
    final nome = json['nome'];
    final perfilId = json['perfilId'];
    if (id is! String ||
        id.isEmpty ||
        email is! String ||
        email.isEmpty ||
        papel is! String ||
        papel.isEmpty) {
      throw const FormatException('Dados obrigatórios do usuário ausentes.');
    }
    if ((nome != null && nome is! String) ||
        (perfilId != null && perfilId is! String)) {
      throw const FormatException('Dados do perfil do usuário inválidos.');
    }
    return Usuario(
      id: id,
      email: email,
      papel: Papel.fromApi(papel),
      nome: nome as String?,
      perfilId: perfilId as String?,
    );
  }
}
