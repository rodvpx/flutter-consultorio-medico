import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';

import '../../viewmodels/recepcionista_view_model.dart';
import '../widgets/empty_view.dart';
import '../widgets/error_view.dart';
import '../widgets/loading_view.dart';
import 'recepcionista_card.dart';
import 'recepcionista_form_screen.dart';

class RecepcionistaListTab extends StatefulWidget {
  const RecepcionistaListTab({super.key});

  @override
  State<RecepcionistaListTab> createState() => _RecepcionistaListTabState();
}

class _RecepcionistaListTabState extends State<RecepcionistaListTab> {
  late final TextEditingController _buscaCtrl;

  @override
  void initState() {
    super.initState();
    _buscaCtrl = TextEditingController();
  }

  @override
  void dispose() {
    _buscaCtrl.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => Scaffold(
    body: Column(
      children: [
        Padding(
          padding: const EdgeInsets.fromLTRB(12, 12, 12, 0),
          child: Row(
            children: [
              Expanded(
                child: TextField(
                  controller: _buscaCtrl,
                  decoration: InputDecoration(
                    labelText: 'Buscar por nome ou CPF',
                    prefixIcon: const Icon(Icons.search),
                    border: const OutlineInputBorder(),
                    suffixIcon: _buscaCtrl.text.isEmpty
                        ? null
                        : IconButton(
                            tooltip: 'Limpar busca',
                            icon: const Icon(Icons.clear),
                            onPressed: () {
                              _buscaCtrl.clear();
                              context.read<RecepcionistaViewModel>().filtrar(
                                '',
                              );
                              setState(() {});
                            },
                          ),
                  ),
                  onChanged: (texto) {
                    context.read<RecepcionistaViewModel>().filtrar(texto);
                    setState(() {});
                  },
                ),
              ),
              const SizedBox(width: 8),
              IconButton.filledTonal(
                tooltip: 'Atualizar lista',
                onPressed: () {
                  final vm = context.read<RecepcionistaViewModel>();
                  if (!vm.isLoading) vm.carregar();
                },
                icon: const Icon(Icons.refresh),
              ),
            ],
          ),
        ),
        Expanded(
          child: Consumer<RecepcionistaViewModel>(
            builder: (context, vm, _) {
              if (vm.isLoading) return const LoadingView();
              if (vm.errorMessage != null) {
                return ErrorView(
                  message: vm.errorMessage!,
                  onRetry: vm.carregar,
                );
              }
              if (vm.itens.isEmpty) {
                return const EmptyView(
                  message: 'Nenhum recepcionista encontrado.',
                );
              }
              return RefreshIndicator(
                onRefresh: vm.carregar,
                child: ListView.separated(
                  physics: const AlwaysScrollableScrollPhysics(),
                  padding: const EdgeInsets.fromLTRB(12, 12, 12, 80),
                  itemCount: vm.itens.length,
                  separatorBuilder: (_, _) =>
                      const Divider(thickness: 1, indent: 8, endIndent: 8),
                  itemBuilder: (context, index) =>
                      RecepcionistaCard(recepcionista: vm.itens[index]),
                ),
              );
            },
          ),
        ),
      ],
    ),
    floatingActionButton: FloatingActionButton(
      tooltip: 'Novo recepcionista',
      onPressed: () => abrirFormularioRecepcionista(context),
      child: const Icon(Icons.add),
    ),
  );
}
