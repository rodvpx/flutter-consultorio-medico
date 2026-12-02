import '../core/api_client.dart';
import '../models/recepcionista.dart';

class RecepcionistaService {
  final ApiClient _api;
  RecepcionistaService(this._api);

  Future<List<Recepcionista>> listar() async {
    final data = await _api.get('/recepcionista/busca/all') as List<dynamic>;
    return data
        .map((e) => Recepcionista.fromJson(e as Map<String, dynamic>))
        .toList();
  }

  Future<Recepcionista> criar(RecepcionistaRequest request) async {
    final data = await _api.post('/recepcionista/cadastro', request.toJson());
    return Recepcionista.fromJson(data as Map<String, dynamic>);
  }

  Future<Recepcionista> atualizar(
    String id,
    RecepcionistaRequest request,
  ) async {
    final data = await _api.put(
      '/recepcionista/atualizar/$id',
      request.toJson(),
    );
    return Recepcionista.fromJson(data as Map<String, dynamic>);
  }

  Future<void> excluir(String id) => _api.delete('/recepcionista/delete/$id');
}
