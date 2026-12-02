import '../core/api_client.dart';
import '../models/consulta.dart';

class ConsultaService {
  final ApiClient _api;
  ConsultaService(this._api);

  Future<List<Consulta>> listarPorPaciente(String pacienteId) async {
    final data =
        await _api.get('/consulta/paciente/$pacienteId') as List<dynamic>;
    return data
        .map((e) => Consulta.fromJson(e as Map<String, dynamic>))
        .toList();
  }

  Future<List<Consulta>> listarMinhas() async {
    final data = await _api.get('/consulta/minhas') as List<dynamic>;
    return data
        .map((e) => Consulta.fromJson(e as Map<String, dynamic>))
        .toList();
  }

  Future<Consulta> agendar(ConsultaRequest request) async {
    final data = await _api.post('/consulta/agendar', request.toJson());
    return Consulta.fromJson(data as Map<String, dynamic>);
  }

  Future<Consulta> alterarStatus(String id, StatusConsulta status) async {
    final data = await _api.put('/consulta/status/$id', status.apiValue);
    return Consulta.fromJson(data as Map<String, dynamic>);
  }
}
