import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';

import '../../core/formatters.dart';
import '../../models/paciente.dart';
import '../../viewmodels/paciente_view_model.dart';
import 'paciente_form_screen.dart';

class PacienteCard extends StatelessWidget {
  final Paciente paciente;
  final bool podeEditar;
  final bool podeExcluir;

  const PacienteCard({
    super.key,
    required this.paciente,
    required this.podeEditar,
    required this.podeExcluir,
  });

  @override
  Widget build(BuildContext context) {
    final cores = Theme.of(context).colorScheme;
    final temTelefone =
        paciente.telefone != null && paciente.telefone!.isNotEmpty;
    final cpfFormatado = Formatters.cpfParaTela(paciente.cpf);
    final direcao = podeEditar && podeExcluir
        ? DismissDirection.horizontal
        : podeEditar
        ? DismissDirection.startToEnd
        : podeExcluir
        ? DismissDirection.endToStart
        : DismissDirection.none;

    return Dismissible(
      key: ValueKey(paciente.id), // id único para cada card
      direction: direcao,
      background: podeEditar
          ? Container(
              // arrastar para a direita edita
              color: cores.primary,
              alignment: Alignment.centerLeft,
              padding: const EdgeInsets.symmetric(horizontal: 20),
              child: const Icon(Icons.edit, color: Colors.white),
            )
          : const SizedBox.shrink(),
      secondaryBackground: podeExcluir
          ? Container(
              // arrastar para a esquerda exclui
              color: cores.error,
              alignment: Alignment.centerRight,
              padding: const EdgeInsets.symmetric(horizontal: 20),
              child: const Icon(Icons.delete, color: Colors.white),
            )
          : const SizedBox.shrink(),
      confirmDismiss: (direction) async {
        if (direction == DismissDirection.startToEnd) {
          if (!podeEditar) return false;
          await abrirFormularioPaciente(context, paciente: paciente);
          return false; // editar nunca remove o item da lista
        }

        if (!podeExcluir) return false;
        final confirmou = await _confirmarExclusao(context, paciente.nome);
        if (confirmou != true || !context.mounted) return false;

        final vm = context.read<PacienteViewModel>();
        final ok = await vm.excluir(paciente.id);
        if (!context.mounted) return false;

        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(
              ok
                  ? '${paciente.nome} excluído.'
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
            child: Icon(Icons.person, color: cores.onPrimaryContainer),
          ),
          title: Text(
            paciente.nome,
            style: const TextStyle(fontWeight: FontWeight.w600),
          ),
          subtitle: Text(
            temTelefone
                ? 'CPF: $cpfFormatado\nTelefone: ${paciente.telefone}'
                : 'CPF: $cpfFormatado',
          ),
          isThreeLine: temTelefone,
          trailing: podeEditar ? const Icon(Icons.chevron_right) : null,
          // Alternativa ao gesto de arrastar.
          onTap: podeEditar
              ? () => abrirFormularioPaciente(context, paciente: paciente)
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
      title: const Text('Excluir paciente'),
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
