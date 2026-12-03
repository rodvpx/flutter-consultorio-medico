import 'package:flutter/services.dart';
import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';

import '../../core/api_config.dart';
import '../../core/formatters.dart';
import '../../core/validators.dart';
import '../../models/medico.dart';
import '../../viewmodels/medico_view_model.dart';

class MedicoFormScreen extends StatefulWidget {
  final Medico? medico; // null = novo; preenchido = edição
  const MedicoFormScreen({super.key, this.medico});

  @override
  State<MedicoFormScreen> createState() => _MedicoFormScreenState();
}

class _MedicoFormScreenState extends State<MedicoFormScreen> {
  final _formKey = GlobalKey<FormState>();
  final _nomeCtrl = TextEditingController();
  final _telefoneCtrl = TextEditingController();
  final _crmCtrl = TextEditingController();
  final _dataCtrl = TextEditingController(); // só exibe a data escolhida
  final _emailCtrl = TextEditingController();
  final _senhaCtrl = TextEditingController();

  DateTime? _dataContratacao;
  Especialidade? _especialidade;
  bool _status = true;
  bool _ocultarSenha = true;

  bool get _editando => widget.medico != null;

  @override
  void initState() {
    super.initState();
    final m = widget.medico;
    if (m != null) {
      _nomeCtrl.text = m.nome;
      _telefoneCtrl.text = m.telefone ?? '';
      _crmCtrl.text = m.crm;
      _dataContratacao = m.dataContratacao;
      if (m.dataContratacao != null) {
        _dataCtrl.text = Formatters.dataParaTela(m.dataContratacao!);
      }
      _especialidade = m.especialidade;
      _status = m.status;
    }
  }

  @override
  void dispose() {
    _nomeCtrl.dispose();
    _telefoneCtrl.dispose();
    _crmCtrl.dispose();
    _dataCtrl.dispose();
    _emailCtrl.dispose();
    _senhaCtrl.dispose();
    super.dispose();
  }

  Future<void> _escolherData() async {
    final agora = DateTime.now();
    final hoje = DateTime(agora.year, agora.month, agora.day);
    var inicial = _dataContratacao ?? hoje;
    if (inicial.isAfter(hoje)) inicial = hoje;
    if (inicial.isBefore(DateTime(1900))) inicial = DateTime(1900);

    final data = await showDatePicker(
      context: context,
      initialDate: inicial,
      firstDate: DateTime(1900),
      lastDate: hoje, // a API não aceita data futura
    );
    if (data != null) {
      setState(() {
        _dataContratacao = data;
        _dataCtrl.text = Formatters.dataParaTela(data);
      });
    }
  }

  Future<void> _salvar() async {
    if (!_formKey.currentState!.validate()) return;
    FocusScope.of(context).unfocus();

    final request = MedicoRequest(
      nome: _nomeCtrl.text.trim(),
      telefone: _telefoneCtrl.text.trim(),
      crm: _crmCtrl.text.trim(),
      especialidade: _especialidade!,
      dataContratacao: _dataContratacao!,
      status: _status,
      email: _editando
          ? ApiConfig.usuarioPlaceholderEmail
          : _emailCtrl.text.trim(),
      senha: _editando ? ApiConfig.usuarioPlaceholderSenha : _senhaCtrl.text,
    );

    final vm = context.read<MedicoViewModel>();
    final ok = _editando
        ? await vm.atualizar(widget.medico!.id, request)
        : await vm.criar(request);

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
    // watch: reconstrói quando isSaving ou fieldErrors mudam.
    final vm = context.watch<MedicoViewModel>();

    return Scaffold(
      appBar: AppBar(title: Text(_editando ? 'Editar médico' : 'Novo médico')),
      body: Form(
        key: _formKey,
        child: ListView(
          padding: const EdgeInsets.all(16),
          children: [
            TextFormField(
              controller: _nomeCtrl,
              textInputAction: TextInputAction.next,
              decoration: InputDecoration(
                labelText: 'Nome',
                border: const OutlineInputBorder(),
                errorText: vm.fieldErrors['nome'],
              ),
              validator: Validators.nome,
            ),
            const SizedBox(height: 16),
            TextFormField(
              controller: _telefoneCtrl,
              keyboardType: TextInputType.phone,
              textInputAction: TextInputAction.next,
              inputFormatters: [TelefoneInputFormatter()],
              decoration: InputDecoration(
                labelText: 'Telefone',
                hintText: '(XX) XXXXX-XXXX',
                border: const OutlineInputBorder(),
                errorText: vm.fieldErrors['telefone'],
              ),
              validator: Validators.telefoneOpcional,
            ),
            const SizedBox(height: 16),
            TextFormField(
              controller: _crmCtrl,
              keyboardType: TextInputType.number,
              textInputAction: TextInputAction.next,
              inputFormatters: [
                FilteringTextInputFormatter.digitsOnly,
                LengthLimitingTextInputFormatter(6),
              ],
              decoration: InputDecoration(
                labelText: 'CRM',
                hintText: '4 a 6 dígitos',
                border: const OutlineInputBorder(),
                errorText: vm.fieldErrors['crm'],
              ),
              validator: Validators.crm,
            ),
            const SizedBox(height: 16),
            DropdownButtonFormField<Especialidade>(
              initialValue: _especialidade,
              isExpanded: true,
              menuMaxHeight: 320,
              decoration: InputDecoration(
                labelText: 'Especialidade',
                border: const OutlineInputBorder(),
                errorText: vm.fieldErrors['especialidade'],
              ),
              hint: const Text('Selecione'),
              items: Especialidade.values
                  .map((e) => DropdownMenuItem(value: e, child: Text(e.label)))
                  .toList(),
              validator: (v) =>
                  v == null ? 'Especialidade é obrigatória.' : null,
              onChanged: (e) => setState(() => _especialidade = e),
            ),
            const SizedBox(height: 16),
            TextFormField(
              controller: _dataCtrl,
              readOnly: true,
              onTap: _escolherData,
              decoration: InputDecoration(
                labelText: 'Data de contratação',
                hintText: 'dd/mm/aaaa',
                border: const OutlineInputBorder(),
                suffixIcon: const Icon(Icons.calendar_today),
                errorText: vm.fieldErrors['dataContratacao'],
              ),
              validator: (_) => _dataContratacao == null
                  ? 'Data de contratação é obrigatória.'
                  : null,
            ),
            const SizedBox(height: 8),
            SwitchListTile(
              contentPadding: EdgeInsets.zero,
              title: const Text('Ativo'),
              subtitle: Text(_status ? 'Médico ativo' : 'Médico inativo'),
              value: _status,
              onChanged: (v) => setState(() => _status = v),
            ),
            if (!_editando) ...[
              const SizedBox(height: 16),
              TextFormField(
                controller: _emailCtrl,
                keyboardType: TextInputType.emailAddress,
                autocorrect: false,
                textInputAction: TextInputAction.next,
                decoration: InputDecoration(
                  labelText: 'E-mail de acesso',
                  border: const OutlineInputBorder(),
                  errorText: vm.fieldErrors['usuario.email'],
                ),
                validator: Validators.email,
              ),
              const SizedBox(height: 16),
              TextFormField(
                controller: _senhaCtrl,
                obscureText: _ocultarSenha,
                textInputAction: TextInputAction.done,
                onFieldSubmitted: (_) {
                  if (!vm.isSaving) _salvar();
                },
                decoration: InputDecoration(
                  labelText: 'Senha de acesso',
                  border: const OutlineInputBorder(),
                  errorText: vm.fieldErrors['usuario.senha'],
                  suffixIcon: IconButton(
                    tooltip: _ocultarSenha ? 'Mostrar senha' : 'Ocultar senha',
                    icon: Icon(
                      _ocultarSenha ? Icons.visibility : Icons.visibility_off,
                    ),
                    onPressed: () =>
                        setState(() => _ocultarSenha = !_ocultarSenha),
                  ),
                ),
                validator: Validators.senha,
              ),
            ],
            const SizedBox(height: 24),
            ElevatedButton(
              onPressed: vm.isSaving ? null : _salvar,
              child: vm.isSaving
                  ? const SizedBox(
                      height: 20,
                      width: 20,
                      child: CircularProgressIndicator(strokeWidth: 2),
                    )
                  : const Text('Salvar'),
            ),
          ],
        ),
      ),
    );
  }
}

// Abre o formulário (novo ou edição) e avisa quando o salvamento funciona.
Future<void> abrirFormularioMedico(
  BuildContext context, {
  Medico? medico,
}) async {
  // Começa sem erros de uma tentativa anterior.
  context.read<MedicoViewModel>().limparErrosFormulario();

  final salvou = await Navigator.push<bool>(
    context,
    MaterialPageRoute(builder: (_) => MedicoFormScreen(medico: medico)),
  );

  if (salvou == true && context.mounted) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(
          medico == null
              ? 'Médico cadastrado com sucesso.'
              : 'Médico atualizado com sucesso.',
        ),
      ),
    );
  }
}
