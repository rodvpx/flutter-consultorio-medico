import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';

import '../../core/api_config.dart';
import '../../core/formatters.dart';
import '../../core/validators.dart';
import '../../models/paciente.dart';
import '../../viewmodels/paciente_view_model.dart';

class PacienteFormScreen extends StatefulWidget {
  final Paciente? paciente; // null = novo; preenchido = edição
  const PacienteFormScreen({super.key, this.paciente});

  @override
  State<PacienteFormScreen> createState() => _PacienteFormScreenState();
}

class _PacienteFormScreenState extends State<PacienteFormScreen> {
  final _formKey = GlobalKey<FormState>();
  final _nomeCtrl = TextEditingController();
  final _cpfCtrl = TextEditingController();
  final _telefoneCtrl = TextEditingController();
  final _enderecoCtrl = TextEditingController();
  final _nascCtrl = TextEditingController(); // só exibe a data escolhida
  final _emailCtrl = TextEditingController();
  final _senhaCtrl = TextEditingController();

  DateTime? _dataNascimento;
  Genero? _genero;
  bool _ocultarSenha = true;

  bool get _editando => widget.paciente != null;

  @override
  void initState() {
    super.initState();
    final p = widget.paciente;
    if (p != null) {
      _nomeCtrl.text = p.nome;
      _cpfCtrl.text = Formatters.cpfParaTela(p.cpf);
      _telefoneCtrl.text = p.telefone ?? '';
      _enderecoCtrl.text = p.endereco ?? '';
      _dataNascimento = p.dataNascimento;
      if (p.dataNascimento != null) {
        _nascCtrl.text = Formatters.dataParaTela(p.dataNascimento!);
      }
      _genero = p.genero;
    }
  }

  @override
  void dispose() {
    _nomeCtrl.dispose();
    _cpfCtrl.dispose();
    _telefoneCtrl.dispose();
    _enderecoCtrl.dispose();
    _nascCtrl.dispose();
    _emailCtrl.dispose();
    _senhaCtrl.dispose();
    super.dispose();
  }

  Future<void> _escolherData() async {
    final agora = DateTime.now();
    final ontem = DateTime(
      agora.year,
      agora.month,
      agora.day,
    ).subtract(const Duration(days: 1));
    var inicial = _dataNascimento ?? DateTime(2000);
    if (inicial.isAfter(ontem)) inicial = ontem;
    if (inicial.isBefore(DateTime(1900))) inicial = DateTime(1900);

    final data = await showDatePicker(
      context: context,
      initialDate: inicial,
      firstDate: DateTime(1900),
      lastDate: ontem, // a API exige data no passado
    );
    if (data != null) {
      setState(() {
        _dataNascimento = data;
        _nascCtrl.text = Formatters.dataParaTela(data);
      });
    }
  }

  Future<void> _salvar() async {
    if (!_formKey.currentState!.validate()) return;
    FocusScope.of(context).unfocus();

    final request = PacienteRequest(
      nome: _nomeCtrl.text.trim(),
      cpf: _cpfCtrl.text.replaceAll(RegExp(r'\D'), ''),
      telefone: _telefoneCtrl.text.trim(),
      endereco: _enderecoCtrl.text.trim(),
      dataNascimento: _dataNascimento,
      genero: _genero,
      email: _editando
          ? ApiConfig.usuarioPlaceholderEmail
          : _emailCtrl.text.trim(),
      senha: _editando ? ApiConfig.usuarioPlaceholderSenha : _senhaCtrl.text,
    );

    final vm = context.read<PacienteViewModel>();
    final ok = _editando
        ? await vm.atualizar(widget.paciente!.id, request)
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
    final vm = context.watch<PacienteViewModel>();

    return Scaffold(
      appBar: AppBar(
        title: Text(_editando ? 'Editar paciente' : 'Novo paciente'),
      ),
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
              controller: _cpfCtrl,
              keyboardType: TextInputType.number,
              textInputAction: TextInputAction.next,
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
              controller: _enderecoCtrl,
              textInputAction: TextInputAction.next,
              decoration: InputDecoration(
                labelText: 'Endereço',
                border: const OutlineInputBorder(),
                errorText: vm.fieldErrors['endereco'],
              ),
              validator: (v) => Validators.opcionalMax(v, 255, 'Endereço'),
            ),
            const SizedBox(height: 16),
            TextFormField(
              controller: _nascCtrl,
              readOnly: true,
              onTap: _escolherData,
              decoration: InputDecoration(
                labelText: 'Data de nascimento',
                hintText: 'dd/mm/aaaa',
                border: const OutlineInputBorder(),
                suffixIcon: _dataNascimento == null
                    ? const Icon(Icons.calendar_today)
                    : IconButton(
                        tooltip: 'Limpar data',
                        icon: const Icon(Icons.clear),
                        onPressed: () => setState(() {
                          _dataNascimento = null;
                          _nascCtrl.clear();
                        }),
                      ),
              ),
            ),
            const SizedBox(height: 16),
            DropdownButtonFormField<Genero>(
              initialValue: _genero,
              decoration: const InputDecoration(
                labelText: 'Gênero',
                border: OutlineInputBorder(),
              ),
              hint: const Text('Selecione'),
              items: Genero.values
                  .map((g) => DropdownMenuItem(value: g, child: Text(g.label)))
                  .toList(),
              onChanged: (g) => setState(() => _genero = g),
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
Future<void> abrirFormularioPaciente(
  BuildContext context, {
  Paciente? paciente,
}) async {
  // Começa sem erros de uma tentativa anterior.
  context.read<PacienteViewModel>().limparErrosFormulario();

  final salvou = await Navigator.push<bool>(
    context,
    MaterialPageRoute(builder: (_) => PacienteFormScreen(paciente: paciente)),
  );

  if (salvou == true && context.mounted) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(
          paciente == null
              ? 'Paciente cadastrado com sucesso.'
              : 'Paciente atualizado com sucesso.',
        ),
      ),
    );
  }
}
