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
  final DateTime? dataNascimento;
  final Genero? genero;

  Paciente({
    required this.id,
    required this.nome,
    required this.cpf,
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
      dataNascimento: nasc == null ? null : DateTime.parse(nasc),
      genero: Genero.fromApi(gen),
    );
  }
}
