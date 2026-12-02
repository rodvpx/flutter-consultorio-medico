import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';

import '../../core/formatters.dart';
import '../../models/paciente.dart';
import '../../viewmodels/paciente_view_model.dart';
import 'paciente_form_screen.dart';

class PacienteCard extends StatelessWidget {
  final Paciente paciente;

  const PacienteCard({super.key, required this.paciente});

  @override
  Widget build(BuildContext context) {
    final temTelefone =
        paciente.telefone != null && paciente.telefone!.isNotEmpty;
    final cpfFormatado = Formatters.cpfParaTela(paciente.cpf);

    return Dismissible(
      key: ValueKey(paciente.id), // id único para cada card
      direction: DismissDirection.horizontal,
      background: Container(
        // arrastar para a direita edita
        color: Colors.blue,
        alignment: Alignment.centerLeft,
        padding: const EdgeInsets.symmetric(horizontal: 20),
        child: const Icon(Icons.edit, color: Colors.white),
      ),
      secondaryBackground: Container(
        // arrastar para a esquerda exclui
        color: Colors.red,
        alignment: Alignment.centerRight,
        padding: const EdgeInsets.symmetric(horizontal: 20),
        child: const Icon(Icons.delete, color: Colors.white),
      ),
      confirmDismiss: (direction) async {
        if (direction == DismissDirection.startToEnd) {
          await abrirFormularioPaciente(context, paciente: paciente);
          return false; // editar nunca remove o item da lista
        }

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
        elevation: 3,
        margin: const EdgeInsets.symmetric(vertical: 8),
        child: ListTile(
          leading: const Icon(Icons.person, size: 32),
          title: Text(paciente.nome),
          subtitle: Text(
            temTelefone
                ? 'CPF: $cpfFormatado\nTelefone: ${paciente.telefone}'
                : 'CPF: $cpfFormatado',
          ),
          isThreeLine: temTelefone,
          trailing: const Icon(Icons.chevron_right),
          // Alternativa ao gesto de arrastar.
          onTap: () => abrirFormularioPaciente(context, paciente: paciente),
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
