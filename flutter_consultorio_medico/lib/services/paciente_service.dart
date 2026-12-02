import '../core/api_client.dart';
import '../models/paciente.dart';

class PacienteService {
  final ApiClient _api;
  PacienteService(this._api);

  Future<List<Paciente>> listar() async {
    final data = await _api.get('/paciente/busca/all') as List<dynamic>;
    return data
        .map((e) => Paciente.fromJson(e as Map<String, dynamic>))
        .toList();
  }

  Future<Paciente> criar(PacienteRequest r) async {
    final data = await _api.post('/paciente/cadastro', r.toJson());
    return Paciente.fromJson(data as Map<String, dynamic>);
  }

  // O PUT exige "usuario" no corpo, mas a API o ignora ao atualizar.
  // Por isso a View envia o usuário fictício de ApiConfig na edição.
  Future<Paciente> atualizar(String id, PacienteRequest r) async {
    final data = await _api.put('/paciente/atualizar/$id', r.toJson());
    return Paciente.fromJson(data as Map<String, dynamic>);
  }

  Future<void> excluir(String id) => _api.delete('/paciente/delete/$id');
}
