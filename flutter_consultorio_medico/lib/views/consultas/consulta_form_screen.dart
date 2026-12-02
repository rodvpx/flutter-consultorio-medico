import 'package:flutter/services.dart';
import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';

import '../../core/validators.dart';
import '../../models/consulta.dart';
import '../../models/usuario.dart';
import '../../viewmodels/auth_view_model.dart';
import '../../viewmodels/consulta_view_model.dart';
import '../../viewmodels/medico_view_model.dart';
import '../../viewmodels/paciente_view_model.dart';
import '../../viewmodels/recepcionista_view_model.dart';

class ConsultaFormScreen extends StatefulWidget {
  final String pacienteId;

  const ConsultaFormScreen({super.key, required this.pacienteId});

  @override
  State<ConsultaFormScreen> createState() => _ConsultaFormScreenState();
}

class _ConsultaFormScreenState extends State<ConsultaFormScreen> {
  final _formKey = GlobalKey<FormState>();
  final _observacoesCtrl = TextEditingController();
  final _dataHoraCtrl = TextEditingController();

  String? _medicoId;
  String? _recepcionistaId;
  DateTime? _dataHora;

  @override
  void dispose() {
    _observacoesCtrl.dispose();
    _dataHoraCtrl.dispose();
    super.dispose();
  }

  Future<void> _escolherDataHora() async {
    final agora = DateTime.now();
    final data = await showDatePicker(
      context: context,
      initialDate: _dataHora ?? agora,
      firstDate: DateTime(agora.year, agora.month, agora.day),
      lastDate: DateTime(agora.year + 5),
    );
    if (data == null || !mounted) return;

    final hora = await showTimePicker(
      context: context,
      initialTime: _dataHora == null
          ? TimeOfDay.fromDateTime(agora)
          : TimeOfDay.fromDateTime(_dataHora!),
    );
    if (hora == null) return;
    final selecionada = DateTime(
      data.year,
      data.month,
      data.day,
      hora.hour,
      hora.minute,
    );
    setState(() {
      _dataHora = selecionada;
      _dataHoraCtrl.text =
          '${selecionada.day.toString().padLeft(2, '0')}/'
          '${selecionada.month.toString().padLeft(2, '0')}/'
          '${selecionada.year} '
          '${selecionada.hour.toString().padLeft(2, '0')}:'
          '${selecionada.minute.toString().padLeft(2, '0')}';
    });
  }

  Future<void> _salvar() async {
    if (!_formKey.currentState!.validate()) return;
    final usuario = context.read<AuthViewModel>().usuario!;
    final recepcionistaId = usuario.papel == Papel.recepcionista
        ? usuario.perfilId
        : _recepcionistaId;
    if (recepcionistaId == null || _medicoId == null || _dataHora == null) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Preencha todos os dados da consulta.')),
      );
      return;
    }

    final vm = context.read<ConsultaViewModel>();
    final ok = await vm.agendar(
      ConsultaRequest(
        pacienteId: widget.pacienteId,
        medicoId: _medicoId!,
        recepcionistaId: recepcionistaId,
        dataHora: _dataHora!,
        observacoes: _observacoesCtrl.text.trim(),
      ),
    );
    if (!mounted) return;
    if (ok) {
      Navigator.pop(context, true);
    } else if (vm.formError != null) {
      ScaffoldMessenger.of(context)
          .showSnackBar(SnackBar(content: Text(vm.formError!)));
    }
  }

  @override
  Widget build(BuildContext context) {
    final medicos = context.watch<MedicoViewModel>();
    final pacientes = context.watch<PacienteViewModel>();
    final recepcionistas = context.watch<RecepcionistaViewModel>();
    final usuario = context.watch<AuthViewModel>().usuario!;
    final vm = context.watch<ConsultaViewModel>();
    final recepcionistaFixo = usuario.papel == Papel.recepcionista;
    final perfilRecepcionistaAusente =
        recepcionistaFixo && usuario.perfilId == null;
    final medicosAtivos = medicos.itens.where((medico) => medico.status);
    final paciente = pacientes.itens.where((p) => p.id == widget.pacienteId);
    final pacienteNome = paciente.isEmpty
        ? 'Paciente selecionado'
        : paciente.first.nome;

    return Scaffold(
      appBar: AppBar(title: const Text('Agendar consulta')),
      body: Form(
        key: _formKey,
        child: ListView(
          padding: const EdgeInsets.all(16),
          children: [
            ListTile(
              contentPadding: EdgeInsets.zero,
              title: const Text('Paciente'),
              subtitle: Text(pacienteNome),
            ),
            DropdownButtonFormField<String>(
              initialValue: _medicoId,
              decoration: InputDecoration(
                labelText: 'Médico',
                border: const OutlineInputBorder(),
                errorText: medicos.errorMessage,
              ),
              hint: const Text('Selecione um médico'),
              items: medicosAtivos
                  .map(
                    (medico) => DropdownMenuItem(
                      value: medico.id,
                      child: Text('${medico.nome} · ${medico.crm}'),
                    ),
                  )
                  .toList(),
              validator: (value) =>
                  value == null ? 'Médico é obrigatório.' : null,
              onChanged: (id) => setState(() => _medicoId = id),
            ),
            if (!medicos.isLoading &&
                medicos.errorMessage == null &&
                medicosAtivos.isEmpty)
              const Padding(
                padding: EdgeInsets.only(top: 8),
                child: Text('Nenhum médico ativo disponível para agendamento.'),
              ),
            const SizedBox(height: 16),
            if (recepcionistaFixo)
              ListTile(
                contentPadding: EdgeInsets.zero,
                title: const Text('Recepcionista'),
                subtitle: Text(
                  perfilRecepcionistaAusente
                      ? 'O perfil não foi associado a uma conta na API.'
                      : usuario.nome ??
                            'Seu perfil de recepcionista será usado.',
                  style: perfilRecepcionistaAusente
                      ? TextStyle(color: Theme.of(context).colorScheme.error)
                      : null,
                ),
              )
            else
              DropdownButtonFormField<String>(
                initialValue: _recepcionistaId,
                decoration: InputDecoration(
                  labelText: 'Recepcionista',
                  border: const OutlineInputBorder(),
                  errorText: recepcionistas.errorMessage,
                ),
                hint: const Text('Selecione um recepcionista'),
                items: recepcionistas.itens
                    .map(
                      (recepcionista) => DropdownMenuItem(
                        value: recepcionista.id,
                        child: Text(recepcionista.nome),
                      ),
                    )
                    .toList(),
                validator: (value) =>
                    value == null ? 'Recepcionista é obrigatório.' : null,
                onChanged: (id) => setState(() => _recepcionistaId = id),
              ),
            if (!recepcionistaFixo && recepcionistas.errorMessage != null) ...[
              const SizedBox(height: 8),
              Text(
                recepcionistas.errorMessage!,
                style: TextStyle(color: Theme.of(context).colorScheme.error),
              ),
              TextButton(
                onPressed: recepcionistas.isLoading
                    ? null
                    : recepcionistas.carregar,
                child: const Text('Tentar novamente'),
              ),
            ],
            if (!recepcionistaFixo &&
                !recepcionistas.isLoading &&
                recepcionistas.errorMessage == null &&
                recepcionistas.itens.isEmpty)
              const Padding(
                padding: EdgeInsets.only(top: 8),
                child: Text('Nenhum recepcionista cadastrado.'),
              ),
            const SizedBox(height: 16),
            TextFormField(
              readOnly: true,
              controller: _dataHoraCtrl,
              onTap: _escolherDataHora,
              decoration: const InputDecoration(
                labelText: 'Data e hora',
                border: OutlineInputBorder(),
                suffixIcon: Icon(Icons.calendar_today),
              ),
              validator: (_) {
                if (_dataHora == null) return 'Data e hora são obrigatórias.';
                if (_dataHora!.isBefore(DateTime.now())) {
                  return 'A data da consulta não pode estar no passado.';
                }
                return null;
              },
            ),
            const SizedBox(height: 16),
            TextFormField(
              controller: _observacoesCtrl,
              maxLength: 500,
              maxLines: 3,
              inputFormatters: [LengthLimitingTextInputFormatter(500)],
              decoration: const InputDecoration(
                labelText: 'Observações',
                border: OutlineInputBorder(),
              ),
              validator: (value) =>
                  Validators.opcionalMax(value, 500, 'Observações'),
            ),
            const SizedBox(height: 24),
            if (medicos.isLoading ||
                (!recepcionistaFixo && recepcionistas.isLoading))
              const Center(child: CircularProgressIndicator()),
            ElevatedButton(
              onPressed:
                  vm.isSaving ||
                      medicos.isLoading ||
                      (!recepcionistaFixo && recepcionistas.isLoading) ||
                      perfilRecepcionistaAusente
                  ? null
                  : _salvar,
              child: vm.isSaving
                  ? const SizedBox(
                      height: 20,
                      width: 20,
                      child: CircularProgressIndicator(strokeWidth: 2),
                    )
                  : const Text('Agendar'),
            ),
          ],
        ),
      ),
    );
  }
}
