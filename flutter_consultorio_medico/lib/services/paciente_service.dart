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
}
