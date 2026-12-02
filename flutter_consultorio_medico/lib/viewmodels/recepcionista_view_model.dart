import 'package:flutter/foundation.dart';

import '../core/api_exception.dart';
import '../models/recepcionista.dart';
import '../services/recepcionista_service.dart';

class RecepcionistaViewModel extends ChangeNotifier {
  final RecepcionistaService _service;
  RecepcionistaViewModel(this._service);

  List<Recepcionista> _todos = [];
  String _filtro = '';

  bool isLoading = false;
  bool isSaving = false;
  String? errorMessage;
  String? formError;
  Map<String, String> fieldErrors = {};

  List<Recepcionista> get itens {
    final filtro = _filtro.toLowerCase();
    final pareceCpf = RegExp(r'^[\d.\-\s]+$').hasMatch(filtro);
    final digitos = pareceCpf ? filtro.replaceAll(RegExp(r'\D'), '') : '';
    final itens =
        _todos
            .where(
              (r) =>
                  filtro.isEmpty ||
                  r.nome.toLowerCase().contains(filtro) ||
                  (digitos.isNotEmpty && r.cpf.contains(digitos)),
            )
            .toList()
          ..sort(
            (a, b) => a.nome.toLowerCase().compareTo(b.nome.toLowerCase()),
          );
    return List.unmodifiable(itens);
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
      _todos.any((r) => r.cpf == cpf && r.id != ignorarId);

  Future<bool> criar(RecepcionistaRequest request) {
    if (cpfJaExiste(request.cpf)) {
      formError = null;
      fieldErrors = {'cpf': 'Já existe um recepcionista com este CPF.'};
      notifyListeners();
      return Future.value(false);
    }
    return _executar(() async {
      _todos = [..._todos, await _service.criar(request)];
    });
  }

  Future<bool> atualizar(String id, RecepcionistaRequest request) {
    if (cpfJaExiste(request.cpf, ignorarId: id)) {
      formError = null;
      fieldErrors = {'cpf': 'Já existe um recepcionista com este CPF.'};
      notifyListeners();
      return Future.value(false);
    }
    return _executar(() async {
      final atualizado = await _service.atualizar(id, request);
      _todos = _todos.map((r) => r.id == id ? atualizado : r).toList();
    });
  }

  Future<bool> excluir(String id) => _executar(() async {
    await _service.excluir(id);
    _todos = _todos.where((r) => r.id != id).toList();
  });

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
