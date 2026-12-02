import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';

import '../../core/api_config.dart';
import '../../core/formatters.dart';
import '../../core/validators.dart';
import '../../models/recepcionista.dart';
import '../../viewmodels/recepcionista_view_model.dart';

class RecepcionistaFormScreen extends StatefulWidget {
  final Recepcionista? recepcionista;

  const RecepcionistaFormScreen({super.key, this.recepcionista});

  @override
  State<RecepcionistaFormScreen> createState() =>
      _RecepcionistaFormScreenState();
}

class _RecepcionistaFormScreenState extends State<RecepcionistaFormScreen> {
  final _formKey = GlobalKey<FormState>();
  final _nomeCtrl = TextEditingController();
  final _cpfCtrl = TextEditingController();
  final _telefoneCtrl = TextEditingController();
  final _dataCtrl = TextEditingController();
  final _emailCtrl = TextEditingController();
  final _senhaCtrl = TextEditingController();

  DateTime? _dataContratacao;
  bool _status = true;
  bool _ocultarSenha = true;

  bool get _editando => widget.recepcionista != null;

  @override
  void initState() {
    super.initState();
    final r = widget.recepcionista;
    if (r != null) {
      _nomeCtrl.text = r.nome;
      _cpfCtrl.text = Formatters.cpfParaTela(r.cpf);
      _telefoneCtrl.text = r.telefone ?? '';
      _dataContratacao = r.dataContratacao;
      if (r.dataContratacao != null) {
        _dataCtrl.text = Formatters.dataParaTela(r.dataContratacao!);
      }
      _status = r.status;
    }
  }

  @override
  void dispose() {
    _nomeCtrl.dispose();
    _cpfCtrl.dispose();
    _telefoneCtrl.dispose();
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
      lastDate: hoje,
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

    final request = RecepcionistaRequest(
      nome: _nomeCtrl.text.trim(),
      cpf: _cpfCtrl.text.replaceAll(RegExp(r'\D'), ''),
      telefone: _telefoneCtrl.text.trim(),
      dataContratacao: _dataContratacao,
      status: _status,
      email: _editando
          ? ApiConfig.usuarioPlaceholderEmail
          : _emailCtrl.text.trim(),
      senha: _editando ? ApiConfig.usuarioPlaceholderSenha : _senhaCtrl.text,
    );
    final vm = context.read<RecepcionistaViewModel>();
    final ok = _editando
        ? await vm.atualizar(widget.recepcionista!.id, request)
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
    final vm = context.watch<RecepcionistaViewModel>();
    return Scaffold(
      appBar: AppBar(
        title: Text(_editando ? 'Editar recepcionista' : 'Novo recepcionista'),
      ),
      body: Form(
        key: _formKey,
        child: ListView(
          padding: const EdgeInsets.all(16),
          children: [
            TextFormField(
              controller: _nomeCtrl,
              decoration: InputDecoration(
                labelText: 'Nome',
                border: const OutlineInputBorder(),
                errorText: vm.fieldErrors['nome'],
              ),
              validator: Validators.nome,
            ),
            const SizedBox(height: 16),
            TextFormField(
              controller: _cpfCtrl,
              keyboardType: TextInputType.number,
              inputFormatters: [CpfInputFormatter()],
              decoration: InputDecoration(
                labelText: 'CPF',
                hintText: '000.000.000-00',
                border: const OutlineInputBorder(),
                errorText: vm.fieldErrors['cpf'],
              ),
              validator: Validators.cpf,
            ),
            const SizedBox(height: 16),
            TextFormField(
              controller: _telefoneCtrl,
              keyboardType: TextInputType.phone,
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
              controller: _dataCtrl,
              readOnly: true,
              onTap: _escolherData,
              decoration: InputDecoration(
                labelText: 'Data de contratação',
                hintText: 'dd/mm/aaaa',
                border: const OutlineInputBorder(),
                suffixIcon: _dataContratacao == null
                    ? const Icon(Icons.calendar_today)
                    : IconButton(
                        tooltip: 'Limpar data',
                        icon: const Icon(Icons.clear),
                        onPressed: () => setState(() {
                          _dataContratacao = null;
                          _dataCtrl.clear();
                        }),
                      ),
              ),
            ),
            SwitchListTile(
              contentPadding: EdgeInsets.zero,
              title: const Text('Ativo'),
              value: _status,
              onChanged: (value) => setState(() => _status = value),
            ),
            if (!_editando) ...[
              const SizedBox(height: 16),
              TextFormField(
                controller: _emailCtrl,
                keyboardType: TextInputType.emailAddress,
                autocorrect: false,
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

Future<void> abrirFormularioRecepcionista(
  BuildContext context, {
  Recepcionista? recepcionista,
}) async {
  context.read<RecepcionistaViewModel>().limparErrosFormulario();
  final salvou = await Navigator.push<bool>(
    context,
    MaterialPageRoute(
      builder: (_) => RecepcionistaFormScreen(recepcionista: recepcionista),
    ),
  );
  if (salvou == true && context.mounted) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(
          recepcionista == null
              ? 'Recepcionista cadastrado com sucesso.'
              : 'Recepcionista atualizado com sucesso.',
        ),
      ),
    );
  }
}
