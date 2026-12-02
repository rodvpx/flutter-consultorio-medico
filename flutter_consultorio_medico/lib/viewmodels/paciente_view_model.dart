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
  bool isSaving = false;
  String? errorMessage; // erro ao carregar a lista
  String? formError; // erro geral ao salvar ou excluir
  Map<String, String> fieldErrors = {}; // erros por campo

  String get filtro => _filtro;

  // Lista filtrada e ordenada por nome (a API não garante ordem).
  List<Paciente> get itens {
    final f = _filtro.toLowerCase();
    // Só compara dígitos com o CPF quando o texto parece um CPF
    // (evita que "João 2" passe a casar com todos os CPFs).
    final pareceCpf = RegExp(r'^[\d.\-\s]+$').hasMatch(f);
    final digitos = pareceCpf ? f.replaceAll(RegExp(r'\D'), '') : '';
    final lista =
        _todos
            .where(
              (p) =>
                  f.isEmpty ||
                  p.nome.toLowerCase().contains(f) ||
                  (digitos.isNotEmpty && p.cpf.contains(digitos)),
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
    formError = null;
    fieldErrors = {};
    notifyListeners();
  }

  void limparErrosFormulario() {
    formError = null;
    fieldErrors = {};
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

  bool cpfJaExiste(String cpf, {String? ignorarId}) =>
      _todos.any((p) => p.cpf == cpf && p.id != ignorarId);

  Future<bool> criar(PacienteRequest r) {
    if (cpfJaExiste(r.cpf)) {
      return _recusar({'cpf': 'Já existe um paciente com este CPF.'});
    }
    return _executar(() async {
      final novo = await _service.criar(r);
      _todos = [..._todos, novo];
    });
  }

  Future<bool> atualizar(String id, PacienteRequest r) {
    if (cpfJaExiste(r.cpf, ignorarId: id)) {
      return _recusar({'cpf': 'Já existe um paciente com este CPF.'});
    }
    return _executar(() async {
      final atualizado = await _service.atualizar(id, r);
      _todos = _todos.map((p) => p.id == id ? atualizado : p).toList();
    });
  }

  Future<bool> excluir(String id) {
    return _executar(() async {
      await _service.excluir(id);
      _todos = _todos.where((p) => p.id != id).toList();
    });
  }

  Future<bool> _recusar(Map<String, String> campos) async {
    formError = null;
    fieldErrors = campos;
    notifyListeners();
    return false;
  }

  // Controla isSaving e captura os erros da API nas ações de escrita.
  Future<bool> _executar(Future<void> Function() acao) async {
    isSaving = true;
    formError = null;
    fieldErrors = {};
    notifyListeners();
    try {
      await acao();
      isSaving = false;
      notifyListeners();
      return true;
    } on ApiException catch (e) {
      formError = e.message;
      fieldErrors = e.fieldErrors;
      isSaving = false;
      notifyListeners();
      return false;
    }
  }
}
