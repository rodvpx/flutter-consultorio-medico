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

  Future<void> carregar(String id) async {
    final requestToken = ++_requestToken;
    pacienteId = id;
    isLoading = true;
    errorMessage = null;
    notifyListeners();
    try {
      final consultas = await _service.listarPorPaciente(id);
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
