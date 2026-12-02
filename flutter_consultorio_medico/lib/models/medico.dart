import '../core/formatters.dart';

enum Especialidade {
  cardiologia('CARDIOLOGIA', 'Cardiologia'),
  pediatria('PEDIATRIA', 'Pediatria'),
  ortopedia('ORTOPEDIA', 'Ortopedia'),
  ginecologia('GINECOLOGIA', 'Ginecologia'),
  dermatologia('DERMATOLOGIA', 'Dermatologia'),
  clinicaGeral('CLINICA_GERAL', 'Clínica Geral'),
  neurologia('NEUROLOGIA', 'Neurologia'),
  psiquiatria('PSIQUIATRIA', 'Psiquiatria'),
  oftalmologia('OFTALMOLOGIA', 'Oftalmologia'),
  otorrinolaringologia('OTORRINOLARINGOLOGIA', 'Otorrinolaringologia'),
  urologia('UROLOGIA', 'Urologia'),
  endocrinologia('ENDOCRINOLOGIA', 'Endocrinologia'),
  gastroenterologia('GASTROENTEROLOGIA', 'Gastroenterologia'),
  reumatologia('REUMATOLOGIA', 'Reumatologia'),
  pneumologia('PNEUMOLOGIA', 'Pneumologia'),
  nefrologia('NEFROLOGIA', 'Nefrologia'),
  hematologia('HEMATOLOGIA', 'Hematologia'),
  oncologia('ONCOLOGIA', 'Oncologia'),
  cirurgiaGeral('CIRURGIA_GERAL', 'Cirurgia Geral'),
  anestesiologia('ANESTESIOLOGIA', 'Anestesiologia'),
  radiologia('RADIOLOGIA', 'Radiologia'),
  medicinaDoTrabalho('MEDICINA_DO_TRABALHO', 'Medicina do Trabalho'),
  geriatria('GERIATRIA', 'Geriatria'),
  infectologia('INFECTOLOGIA', 'Infectologia'),
  medicinaDeFamilia('MEDICINA_DE_FAMILIA', 'Medicina de Família'),
  cirurgiaVascular('CIRURGIA_VASCULAR', 'Cirurgia Vascular'),
  coloproctologia('COLOPROCTOLOGIA', 'Coloproctologia');

  final String apiValue;
  final String label;

  const Especialidade(this.apiValue, this.label);

  // Converte o texto da API para o enum do Dart.
  static Especialidade? fromApi(String? value) {
    for (final especialidade in Especialidade.values) {
      if (especialidade.apiValue == value) return especialidade;
    }
    return null;
  }
}

class Medico {
  final String id;
  final String nome;
  final String crm;
  final String? telefone;
  final Especialidade? especialidade;
  final DateTime? dataContratacao;
  final bool status;

  Medico({
    required this.id,
    required this.nome,
    required this.crm,
    this.telefone,
    this.especialidade,
    this.dataContratacao,
    required this.status,
  });

  factory Medico.fromJson(Map<String, dynamic> json) {
    final data = json['dataContratacao'] as String?;
    return Medico(
      id: json['id'] as String,
      nome: json['nome'] as String,
      crm: json['crm'] as String,
      telefone: json['telefone'] as String?,
      especialidade: Especialidade.fromApi(json['especialidade'] as String?),
      dataContratacao: data == null ? null : DateTime.parse(data),
      status: json['status'] as bool? ?? true,
    );
  }
}

// Dados enviados no cadastro e na atualização.
class MedicoRequest {
  final String nome;
  final String? telefone;
  final String crm;
  final Especialidade especialidade;
  final DateTime dataContratacao;
  final bool status;
  final String email;
  final String senha;

  MedicoRequest({
    required this.nome,
    this.telefone,
    required this.crm,
    required this.especialidade,
    required this.dataContratacao,
    required this.status,
    required this.email,
    required this.senha,
  });

  Map<String, dynamic> toJson() => {
    'nome': nome,
    'telefone': (telefone == null || telefone!.isEmpty) ? null : telefone,
    'crm': crm,
    'especialidade': especialidade.apiValue,
    'dataContratacao': Formatters.dataParaApi(dataContratacao),
    'status': status,
    'usuario': {'email': email, 'senha': senha},
  };
}
