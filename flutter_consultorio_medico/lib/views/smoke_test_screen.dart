// ARQUIVO TEMPORÁRIO DA ETAPA 1: teste de fumaça da camada de rede.
// Será removido na Etapa 2, quando a tela de login de verdade entrar no lugar.

import 'package:material_ui/material_ui.dart';

import '../core/api_client.dart';
import '../core/api_exception.dart';

class SmokeTestScreen extends StatefulWidget {
  const SmokeTestScreen({super.key});

  @override
  State<SmokeTestScreen> createState() => _SmokeTestScreenState();
}

class _SmokeTestScreenState extends State<SmokeTestScreen> {
  final _emailCtrl = TextEditingController();
  final _senhaCtrl = TextEditingController();

  bool _ocultarSenha = true;
  bool _isLoading = false;
  bool _sucesso = false;
  String? _mensagem;

  @override
  void dispose() {
    _emailCtrl.dispose();
    _senhaCtrl.dispose();
    super.dispose();
  }

  Future<void> _testar() async {
    final email = _emailCtrl.text.trim();
    final senha = _senhaCtrl.text;

    if (email.isEmpty || senha.isEmpty) {
      setState(() {
        _sucesso = false;
        _mensagem = 'Informe e-mail e senha.';
      });
      return;
    }

    setState(() {
      _isLoading = true;
      _mensagem = null;
    });

    final api = ApiClient();
    api.setCredentials(email, senha);

    var sucesso = false;
    late String mensagem;
    try {
      final data = await api.get('/medico/busca/all');
      final lista = (data as List<dynamic>?) ?? [];
      final nomes = lista
          .map((item) => (item as Map<String, dynamic>)['nome'] as String)
          .join(', ');
      sucesso = true;
      mensagem = lista.isEmpty
          ? 'Conexão OK. A lista de médicos está vazia.'
          : 'Conexão OK. ${lista.length} médico(s): $nomes';
    } on ApiException catch (e) {
      mensagem = e.statusCode == 401
          ? 'E-mail ou senha incorretos.'
          : e.message;
    } finally {
      api.clearCredentials();
    }

    if (!mounted) return;
    setState(() {
      _isLoading = false;
      _sucesso = sucesso;
      _mensagem = mensagem;
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Consultório Médico')),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            const Text(
              'Teste temporário da camada de rede',
              style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold),
            ),
            const SizedBox(height: 8),
            const Text(
              'Use o e-mail e a senha do usuário ADMIN da API. '
              'Nada é salvo no dispositivo.',
            ),
            const SizedBox(height: 24),
            TextField(
              controller: _emailCtrl,
              keyboardType: TextInputType.emailAddress,
              autocorrect: false,
              decoration: const InputDecoration(
                labelText: 'E-mail',
                border: OutlineInputBorder(),
              ),
            ),
            const SizedBox(height: 12),
            TextField(
              controller: _senhaCtrl,
              obscureText: _ocultarSenha,
              decoration: InputDecoration(
                labelText: 'Senha',
                border: const OutlineInputBorder(),
                suffixIcon: IconButton(
                  tooltip: _ocultarSenha ? 'Mostrar senha' : 'Ocultar senha',
                  icon: Icon(
                    _ocultarSenha ? Icons.visibility : Icons.visibility_off,
                  ),
                  onPressed: () =>
                      setState(() => _ocultarSenha = !_ocultarSenha),
                ),
              ),
            ),
            const SizedBox(height: 20),
            ElevatedButton(
              onPressed: _isLoading ? null : _testar,
              child: _isLoading
                  ? const SizedBox(
                      height: 20,
                      width: 20,
                      child: CircularProgressIndicator(strokeWidth: 2),
                    )
                  : const Text('Testar conexão'),
            ),
            const SizedBox(height: 20),
            if (_mensagem != null)
              Card(
                color: _sucesso ? Colors.green.shade50 : Colors.red.shade50,
                child: Padding(
                  padding: const EdgeInsets.all(16),
                  child: Text(
                    _mensagem!,
                    style: TextStyle(
                      color: _sucesso
                          ? Colors.green.shade900
                          : Colors.red.shade900,
                    ),
                  ),
                ),
              ),
          ],
        ),
      ),
    );
  }
}
