import 'package:flutter_test/flutter_test.dart';
import 'package:flutter_consultorio_medico/models/usuario.dart';

void main() {
  test('converte a identidade devolvida pela API', () {
    final usuario = Usuario.fromJson({
      'id': 'conta-1',
      'email': 'ana@example.com',
      'papel': 'RECEPCIONISTA',
      'nome': 'Ana Silva',
      'perfilId': 'recepcionista-1',
    });

    expect(usuario.id, 'conta-1');
    expect(usuario.email, 'ana@example.com');
    expect(usuario.papel, Papel.recepcionista);
    expect(usuario.nome, 'Ana Silva');
    expect(usuario.perfilId, 'recepcionista-1');
  });

  test('papéis refletem as permissões de escrita da API', () {
    expect(Papel.admin.podeExcluirPacientes, isTrue);
    expect(Papel.admin.podeGerenciarMedicos, isTrue);
    expect(Papel.admin.podeGerenciarRecepcionistas, isTrue);
    expect(Papel.recepcionista.podeCriarOuEditarPacientes, isTrue);
    expect(Papel.recepcionista.podeExcluirPacientes, isFalse);
    expect(Papel.recepcionista.podeGerenciarConsultas, isTrue);
    expect(Papel.medico.podeListarConsultas, isTrue);
    expect(Papel.medico.podeGerenciarConsultas, isFalse);
    expect(Papel.medico.podeGerenciarMedicos, isFalse);
    expect(Papel.paciente.podeListarConsultas, isTrue);
    expect(Papel.paciente.podeListarPacientes, isFalse);
    expect(Papel.paciente.podeGerenciarConsultas, isFalse);
  });
}
