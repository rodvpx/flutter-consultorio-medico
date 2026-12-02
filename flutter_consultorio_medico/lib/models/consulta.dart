enum StatusConsulta {
  agendada('AGENDADA', 'Agendada'),
  cancelada('CANCELADA', 'Cancelada'),
  realizada('REALIZADA', 'Realizada'),
  finalizada('FINALIZADA', 'Finalizada');

  final String apiValue;
  final String label;

  const StatusConsulta(this.apiValue, this.label);

  static StatusConsulta fromApi(String value) =>
      StatusConsulta.values.firstWhere((status) => status.apiValue == value);
}

class Consulta {
  final String id;
  final String pacienteNome;
  final String medicoNome;
  final String recepcionistaNome;
  final DateTime dataHora;
  final StatusConsulta status;
  final String? motivoCancelamento;
  final String? observacoes;

  const Consulta({
    required this.id,
    required this.pacienteNome,
    required this.medicoNome,
    required this.recepcionistaNome,
    required this.dataHora,
    required this.status,
    this.motivoCancelamento,
    this.observacoes,
  });

  factory Consulta.fromJson(Map<String, dynamic> json) => Consulta(
    id: json['id'] as String,
    pacienteNome: json['pacienteNome'] as String,
    medicoNome: json['medicoNome'] as String,
    recepcionistaNome: json['recepcionistaNome'] as String,
    dataHora: DateTime.parse(json['dataHora'] as String),
    status: StatusConsulta.fromApi(json['status'] as String),
    motivoCancelamento: json['motivoCancelamento'] as String?,
    observacoes: json['observacoes'] as String?,
  );
}

class ConsultaRequest {
  final String pacienteId;
  final String medicoId;
  final String recepcionistaId;
  final DateTime dataHora;
  final String? observacoes;

  const ConsultaRequest({
    required this.pacienteId,
    required this.medicoId,
    required this.recepcionistaId,
    required this.dataHora,
    this.observacoes,
  });

  Map<String, dynamic> toJson() => {
    'pacienteId': pacienteId,
    'medicoId': medicoId,
    'recepcionistaId': recepcionistaId,
    'dataHora': _dataHoraParaApi(dataHora),
    'observacoes': observacoes == null || observacoes!.isEmpty
        ? null
        : observacoes,
  };

  static String _dataHoraParaApi(DateTime value) {
    final data = value.toIso8601String();
    return data.length >= 19 ? data.substring(0, 19) : data;
  }
}
