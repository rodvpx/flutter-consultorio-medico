import '../core/formatters.dart';

class Recepcionista {
  final String id;
  final String nome;
  final String cpf;
  final String? telefone;
  final DateTime? dataContratacao;
  final bool status;

  const Recepcionista({
    required this.id,
    required this.nome,
    required this.cpf,
    this.telefone,
    this.dataContratacao,
    required this.status,
  });

  factory Recepcionista.fromJson(Map<String, dynamic> json) {
    final data = json['dataContratacao'] as String?;
    return Recepcionista(
      id: json['id'] as String,
      nome: json['nome'] as String,
      cpf: json['cpf'] as String,
      telefone: json['telefone'] as String?,
      dataContratacao: data == null ? null : DateTime.parse(data),
      status: json['status'] as bool,
    );
  }
}

class RecepcionistaRequest {
  final String nome;
  final String cpf;
  final String? telefone;
  final DateTime? dataContratacao;
  final bool status;
  final String email;
  final String senha;

  const RecepcionistaRequest({
    required this.nome,
    required this.cpf,
    this.telefone,
    this.dataContratacao,
    required this.status,
    required this.email,
    required this.senha,
  });

  Map<String, dynamic> toJson() => {
    'nome': nome,
    'cpf': cpf,
    'telefone': telefone == null || telefone!.isEmpty ? null : telefone,
    'dataContratacao': dataContratacao == null
        ? null
        : Formatters.dataParaApi(dataContratacao!),
    'status': status,
    'usuario': {'email': email, 'senha': senha},
  };
}
