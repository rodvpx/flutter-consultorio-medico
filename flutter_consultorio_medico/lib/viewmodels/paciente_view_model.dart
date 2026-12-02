import 'package:flutter/foundation.dart';

import '../core/api_exception.dart';
import '../models/paciente.dart';
import '../services/paciente_service.dart';

class PacienteViewModel extends ChangeNotifier {
  final PacienteService _service;
  PacienteViewModel(this._service);

  List<Paciente> _todos = [];
  String _filtro = '';

  bool isLoading = false;
  String? errorMessage; // erro ao carregar a lista

  String get filtro => _filtro;

  // Lista filtrada e ordenada por nome (a API não garante ordem).
  List<Paciente> get itens {
    final f = _filtro.toLowerCase();
    final lista =
        _todos
            .where(
              (p) =>
                  f.isEmpty ||
                  p.nome.toLowerCase().contains(f) ||
                  p.cpf.contains(f),
            )
            .toList()
          ..sort(
            (a, b) => a.nome.toLowerCase().compareTo(b.nome.toLowerCase()),
          );
    return List.unmodifiable(lista);
  }

  void filtrar(String texto) {
    _filtro = texto.trim();
    notifyListeners();
  }

  void limpar() {
    _todos = [];
    _filtro = '';
    errorMessage = null;
    notifyListeners();
  }

  Future<void> carregar() async {
    isLoading = true;
    errorMessage = null;
    notifyListeners();
    try {
      _todos = await _service.listar();
    } on ApiException catch (e) {
      errorMessage = e.message;
    }
    isLoading = false;
    notifyListeners();
  }
}
