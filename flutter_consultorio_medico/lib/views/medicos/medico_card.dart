import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';

import '../../models/medico.dart';
import '../../viewmodels/medico_view_model.dart';
import 'medico_form_screen.dart';

class MedicoCard extends StatelessWidget {
  final Medico medico;
  final bool podeGerenciar;

  const MedicoCard({
    super.key,
    required this.medico,
    required this.podeGerenciar,
  });

  @override
  Widget build(BuildContext context) {
    final cores = Theme.of(context).colorScheme;
    final especialidade =
        medico.especialidade?.label ?? 'Especialidade não informada';

    return Dismissible(
      key: ValueKey(medico.id), // id único para cada card
      direction: podeGerenciar
          ? DismissDirection.horizontal
          : DismissDirection.none,
      background: podeGerenciar
          ? Container(
              // arrastar para a direita edita
              color: cores.primary,
              alignment: Alignment.centerLeft,
              padding: const EdgeInsets.symmetric(horizontal: 20),
              child: const Icon(Icons.edit, color: Colors.white),
            )
          : const SizedBox.shrink(),
      secondaryBackground: podeGerenciar
          ? Container(
              // arrastar para a esquerda exclui
              color: cores.error,
              alignment: Alignment.centerRight,
              padding: const EdgeInsets.symmetric(horizontal: 20),
              child: const Icon(Icons.delete, color: Colors.white),
            )
          : const SizedBox.shrink(),
      confirmDismiss: (direction) async {
        if (!podeGerenciar) return false;
        if (direction == DismissDirection.startToEnd) {
          await abrirFormularioMedico(context, medico: medico);
          return false; // editar nunca remove o item da lista
        }

        final confirmou = await _confirmarExclusao(context, medico.nome);
        if (confirmou != true || !context.mounted) return false;

        final vm = context.read<MedicoViewModel>();
        final ok = await vm.excluir(medico.id);
        if (!context.mounted) return false;

        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(
              ok
                  ? '${medico.nome} excluído.'
                  : (vm.formError ?? 'Falha ao excluir.'),
            ),
          ),
        );
        return ok; // true remove o item da tela
      },
      child: Card(
        child: ListTile(
          leading: CircleAvatar(
            backgroundColor: cores.primaryContainer,
            child: Icon(
              Icons.medical_services,
              color: cores.onPrimaryContainer,
            ),
          ),
          title: Text(
            medico.nome,
            style: const TextStyle(fontWeight: FontWeight.w600),
          ),
          subtitle: Text(
            'CRM: ${medico.crm}\n$especialidade\n'
            '${medico.status ? 'Ativo' : 'Inativo'}',
          ),
          isThreeLine: true,
          trailing: podeGerenciar
              ? Icon(
                  Icons.circle,
                  size: 12,
                  color: medico.status ? Colors.green : Colors.grey,
                )
              : null,
          // Alternativa ao gesto de arrastar.
          onTap: podeGerenciar
              ? () => abrirFormularioMedico(context, medico: medico)
              : null,
        ),
      ),
    );
  }
}

Future<bool?> _confirmarExclusao(BuildContext context, String nome) {
  return showDialog<bool>(
    context: context,
    builder: (ctx) => AlertDialog(
      title: const Text('Excluir médico'),
      content: Text('Deseja excluir $nome? Esta ação não pode ser desfeita.'),
      actions: [
        TextButton(
          onPressed: () => Navigator.pop(ctx, false),
          child: const Text('Cancelar'),
        ),
        TextButton(
          onPressed: () => Navigator.pop(ctx, true),
          child: const Text('Excluir'),
        ),
      ],
    ),
  );
}
