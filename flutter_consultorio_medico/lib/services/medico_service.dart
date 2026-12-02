import '../core/api_client.dart';
import '../models/medico.dart';

class MedicoService {
  final ApiClient _api;
  MedicoService(this._api);

  Future<List<Medico>> listar() async {
    final data = await _api.get('/medico/busca/all') as List<dynamic>;
    return data.map((e) => Medico.fromJson(e as Map<String, dynamic>)).toList();
  }

  Future<Medico> criar(MedicoRequest r) async {
    final data = await _api.post('/medico/cadastro', r.toJson());
    return Medico.fromJson(data as Map<String, dynamic>);
  }

  // O PUT exige "usuario" no corpo, mas a API o ignora ao atualizar.
  // Por isso a View envia o usuário fictício de ApiConfig na edição.
  Future<Medico> atualizar(String id, MedicoRequest r) async {
    final data = await _api.put('/medico/atualizar/$id', r.toJson());
    return Medico.fromJson(data as Map<String, dynamic>);
  }

  Future<void> excluir(String id) => _api.delete('/medico/delete/$id');
}
