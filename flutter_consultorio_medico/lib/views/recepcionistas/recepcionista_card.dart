import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';

import '../../core/formatters.dart';
import '../../models/recepcionista.dart';
import '../../viewmodels/recepcionista_view_model.dart';
import 'recepcionista_form_screen.dart';

class RecepcionistaCard extends StatelessWidget {
  final Recepcionista recepcionista;

  const RecepcionistaCard({super.key, required this.recepcionista});

  @override
  Widget build(BuildContext context) {
    final cores = Theme.of(context).colorScheme;
    return Dismissible(
      key: ValueKey(recepcionista.id),
      direction: DismissDirection.horizontal,
      background: Container(
        color: cores.primary,
        alignment: Alignment.centerLeft,
        padding: const EdgeInsets.symmetric(horizontal: 20),
        child: const Icon(Icons.edit, color: Colors.white),
      ),
      secondaryBackground: Container(
        color: cores.error,
        alignment: Alignment.centerRight,
        padding: const EdgeInsets.symmetric(horizontal: 20),
        child: const Icon(Icons.delete, color: Colors.white),
      ),
      confirmDismiss: (direction) async {
        if (direction == DismissDirection.startToEnd) {
          await abrirFormularioRecepcionista(
            context,
            recepcionista: recepcionista,
          );
          return false;
        }

        final confirmou = await showDialog<bool>(
          context: context,
          builder: (dialogContext) => AlertDialog(
            title: const Text('Excluir recepcionista'),
            content: Text(
              'Deseja excluir ${recepcionista.nome}? Esta ação não pode ser desfeita.',
            ),
            actions: [
              TextButton(
                onPressed: () => Navigator.pop(dialogContext, false),
                child: const Text('Cancelar'),
              ),
              TextButton(
                onPressed: () => Navigator.pop(dialogContext, true),
                child: const Text('Excluir'),
              ),
            ],
          ),
        );
        if (confirmou != true || !context.mounted) return false;

        final vm = context.read<RecepcionistaViewModel>();
        final ok = await vm.excluir(recepcionista.id);
        if (!context.mounted) return false;
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(
              ok
                  ? '${recepcionista.nome} excluído.'
                  : (vm.formError ?? 'Falha ao excluir.'),
            ),
          ),
        );
        return ok;
      },
      child: Card(
        child: ListTile(
          leading: CircleAvatar(
            backgroundColor: cores.primaryContainer,
            child: Icon(Icons.support_agent, color: cores.onPrimaryContainer),
          ),
          title: Text(
            recepcionista.nome,
            style: const TextStyle(fontWeight: FontWeight.w600),
          ),
          subtitle: Text(
            'CPF: ${Formatters.cpfParaTela(recepcionista.cpf)}\n'
            '${recepcionista.telefone == null ? '' : 'Telefone: ${recepcionista.telefone}\n'}'
            'Status: ${recepcionista.status ? 'Ativo' : 'Inativo'}',
          ),
          isThreeLine: true,
          trailing: const Icon(Icons.chevron_right),
          onTap: () => abrirFormularioRecepcionista(
            context,
            recepcionista: recepcionista,
          ),
        ),
      ),
    );
  }
}
