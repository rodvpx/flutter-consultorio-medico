import '../core/formatters.dart';

enum Genero {
  masculino('MASCULINO', 'Masculino'),
  feminino('FEMININO', 'Feminino'),
  outros('OUTROS', 'Outros');

  final String apiValue;
  final String label;

  const Genero(this.apiValue, this.label);

  // Converte o texto da API para o enum do Dart.
  static Genero? fromApi(String? value) {
    for (final genero in Genero.values) {
      if (genero.apiValue == value) return genero;
    }
    return null;
  }
}

class Paciente {
  final String id;
  final String nome;
  final String cpf;
  final String? telefone;
  final String? endereco;
  final DateTime? dataNascimento;
  final Genero? genero;

  Paciente({
    required this.id,
    required this.nome,
    required this.cpf,
    this.telefone,
    this.endereco,
    this.dataNascimento,
    this.genero,
  });

  factory Paciente.fromJson(Map<String, dynamic> json) {
    final nasc = json['dataNascimento'] as String?;
    final gen = json['genero'] as String?;
    return Paciente(
      id: json['id'] as String,
      nome: json['nome'] as String,
      cpf: json['cpf'] as String,
      telefone: json['telefone'] as String?,
      endereco: json['endereco'] as String?,
      dataNascimento: nasc == null ? null : DateTime.parse(nasc),
      genero: Genero.fromApi(gen),
    );
  }
}

// Dados enviados no cadastro e na atualização.
class PacienteRequest {
  final String nome;
  final String cpf;
  final String? telefone;
  final String? endereco;
  final DateTime? dataNascimento;
  final Genero? genero;
  final String email;
  final String senha;

  PacienteRequest({
    required this.nome,
    required this.cpf,
    this.telefone,
    this.endereco,
    this.dataNascimento,
    this.genero,
    required this.email,
    required this.senha,
  });

  Map<String, dynamic> toJson() => {
    'nome': nome,
    'cpf': cpf,
    'telefone': (telefone == null || telefone!.isEmpty) ? null : telefone,
    'endereco': (endereco == null || endereco!.isEmpty) ? null : endereco,
    'dataNascimento': dataNascimento == null
        ? null
        : Formatters.dataParaApi(dataNascimento!),
    'genero': genero?.apiValue,
    'usuario': {'email': email, 'senha': senha},
  };
}
