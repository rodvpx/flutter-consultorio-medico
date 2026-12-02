import 'package:flutter/foundation.dart';

import '../core/api_exception.dart';
import '../models/medico.dart';
import '../services/medico_service.dart';

class MedicoViewModel extends ChangeNotifier {
  final MedicoService _service;
  MedicoViewModel(this._service);

  List<Medico> _todos = [];
  String _filtro = '';

  bool isLoading = false;
  bool isSaving = false;
  String? errorMessage; // erro ao carregar a lista
  String? formError; // erro geral ao salvar ou excluir
  Map<String, String> fieldErrors = {}; // erros por campo

  String get filtro => _filtro;

  // Lista filtrada e ordenada por nome (a API não garante ordem).
  List<Medico> get itens {
    final f = _filtro.toLowerCase();
    // CRM só tem dígitos, então a busca por CRM só vale nesse caso.
    final pareceCrm = RegExp(r'^\d+$').hasMatch(f);
    final lista =
        _todos
            .where(
              (m) =>
                  f.isEmpty ||
                  m.nome.toLowerCase().contains(f) ||
                  (pareceCrm && m.crm.contains(f)),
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

  bool crmJaExiste(String crm, {String? ignorarId}) =>
      _todos.any((m) => m.crm == crm && m.id != ignorarId);

  Future<bool> criar(MedicoRequest r) {
    if (crmJaExiste(r.crm)) {
      return _recusar({'crm': 'Já existe um médico com este CRM.'});
    }
    return _executar(() async {
      final novo = await _service.criar(r);
      _todos = [..._todos, novo];
    });
  }

  Future<bool> atualizar(String id, MedicoRequest r) {
    if (crmJaExiste(r.crm, ignorarId: id)) {
      return _recusar({'crm': 'Já existe um médico com este CRM.'});
    }
    return _executar(() async {
      final atualizado = await _service.atualizar(id, r);
      _todos = _todos.map((m) => m.id == id ? atualizado : m).toList();
    });
  }

  Future<bool> excluir(String id) {
    return _executar(() async {
      await _service.excluir(id);
      _todos = _todos.where((m) => m.id != id).toList();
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
