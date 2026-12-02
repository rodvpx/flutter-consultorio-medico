import 'package:material_ui/material_ui.dart';

import '../../models/paciente.dart';

class PacienteCard extends StatelessWidget {
  final Paciente paciente;

  const PacienteCard({super.key, required this.paciente});

  @override
  Widget build(BuildContext context) {
    return Card(
      elevation: 3,
      margin: const EdgeInsets.symmetric(vertical: 8),
      child: ListTile(
        leading: const Icon(Icons.person, size: 32),
        title: Text(paciente.nome),
        subtitle: Text('CPF: ${paciente.cpf}'),
      ),
    );
  }
}
