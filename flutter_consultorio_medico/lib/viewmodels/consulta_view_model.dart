import 'package:flutter/foundation.dart';

import '../core/api_exception.dart';
import '../models/consulta.dart';
import '../services/consulta_service.dart';

class ConsultaViewModel extends ChangeNotifier {
  final ConsultaService _service;
  ConsultaViewModel(this._service);

  List<Consulta> itens = [];
  String? pacienteId;
  bool isLoading = false;
  bool isSaving = false;
  String? errorMessage;
  String? formError;
  int _requestToken = 0;

  Future<void> carregar(String id) => _carregar(
    () => _service.listarPorPaciente(id),
    pacienteId: id,
  );

  Future<void> carregarMinhas() => _carregar(_service.listarMinhas);

  Future<void> _carregar(
    Future<List<Consulta>> Function() buscar, {
    String? pacienteId,
  }) async {
    final requestToken = ++_requestToken;
    this.pacienteId = pacienteId;
    isLoading = true;
    errorMessage = null;
    notifyListeners();
    try {
      final consultas = await buscar();
      if (requestToken != _requestToken) return;
      itens = consultas;
      _ordenar();
    } on ApiException catch (e) {
      if (requestToken != _requestToken) return;
      errorMessage = e.message;
    }
    if (requestToken != _requestToken) return;
    isLoading = false;
    notifyListeners();
  }

  Future<bool> agendar(ConsultaRequest request) async {
    isSaving = true;
    formError = null;
    notifyListeners();
    try {
      itens = [...itens, await _service.agendar(request)];
      _ordenar();
      isSaving = false;
      notifyListeners();
      return true;
    } on ApiException catch (e) {
      formError = e.message;
      isSaving = false;
      notifyListeners();
      return false;
    }
  }

  Future<bool> alterarStatus(String id, StatusConsulta status) async {
    isSaving = true;
    formError = null;
    notifyListeners();
    try {
      final atualizada = await _service.alterarStatus(id, status);
      itens = itens
          .map((consulta) => consulta.id == id ? atualizada : consulta)
          .toList();
      _ordenar();
      isSaving = false;
      notifyListeners();
      return true;
    } on ApiException catch (e) {
      formError = e.message;
      isSaving = false;
      notifyListeners();
      return false;
    }
  }

  void limpar() {
    _requestToken++;
    itens = [];
    pacienteId = null;
    isLoading = false;
    isSaving = false;
    errorMessage = null;
    formError = null;
    notifyListeners();
  }

  void _ordenar() {
    itens.sort((a, b) => a.dataHora.compareTo(b.dataHora));
  }
}
