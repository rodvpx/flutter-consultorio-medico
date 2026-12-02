package br.com.rodrigo.consultorio_medico_api.service;

import br.com.rodrigo.consultorio_medico_api.dto.usuario.UsuarioResponse;
import br.com.rodrigo.consultorio_medico_api.entity.Medico;
import br.com.rodrigo.consultorio_medico_api.entity.Recepcionista;
import br.com.rodrigo.consultorio_medico_api.entity.Role;
import br.com.rodrigo.consultorio_medico_api.entity.Usuario;
import br.com.rodrigo.consultorio_medico_api.repository.MedicoRepository;
import br.com.rodrigo.consultorio_medico_api.repository.PacienteRepository;
import br.com.rodrigo.consultorio_medico_api.repository.RecepcionistaRepository;
import br.com.rodrigo.consultorio_medico_api.repository.UsuarioRepository;
import org.junit.jupiter.api.Test;
import org.junit.jupiter.api.extension.ExtendWith;
import org.mockito.InjectMocks;
import org.mockito.Mock;
import org.mockito.junit.jupiter.MockitoExtension;

import java.util.Optional;
import java.util.UUID;

import static org.assertj.core.api.Assertions.assertThat;
import static org.mockito.Mockito.verify;
import static org.mockito.Mockito.when;

@ExtendWith(MockitoExtension.class)
class UsuarioServiceTest {

    @Mock
    private UsuarioRepository usuarioRepository;

    @Mock
    private PacienteRepository pacienteRepository;

    @Mock
    private MedicoRepository medicoRepository;

    @Mock
    private RecepcionistaRepository recepcionistaRepository;

    @InjectMocks
    private UsuarioService service;

    @Test
    void deveRetornarDadosDoMedicoAssociado() {
        UUID usuarioId = UUID.randomUUID();
        UUID medicoId = UUID.randomUUID();
        Usuario usuario = usuario(usuarioId, Role.MEDICO);
        Medico medico = new Medico();
        medico.setId(medicoId);
        medico.setNome("Dr. Carlos");

        when(usuarioRepository.findByEmail("carlos@example.com")).thenReturn(Optional.of(usuario));
        when(medicoRepository.findByUsuario_Id(usuarioId)).thenReturn(Optional.of(medico));

        UsuarioResponse response = service.buscarPorEmail("carlos@example.com");

        assertThat(response).isEqualTo(new UsuarioResponse(
                usuarioId, "carlos@example.com", "MEDICO", "Dr. Carlos", medicoId));
        verify(medicoRepository).findByUsuario_Id(usuarioId);
    }

    @Test
    void deveRetornarAdminSemPerfilAssociado() {
        UUID usuarioId = UUID.randomUUID();
        when(usuarioRepository.findByEmail("admin@example.com"))
                .thenReturn(Optional.of(usuario(usuarioId, Role.ADMIN)));

        UsuarioResponse response = service.buscarPorEmail("admin@example.com");

        assertThat(response).isEqualTo(new UsuarioResponse(
                usuarioId, "admin@example.com", "ADMIN", null, null));
    }

    @Test
    void deveRetornarIdDoPerfilDeRecepcionistaParaAgendamento() {
        UUID usuarioId = UUID.randomUUID();
        UUID perfilId = UUID.randomUUID();
        Usuario usuario = usuario(usuarioId, Role.RECEPCIONISTA);
        Recepcionista recepcionista = new Recepcionista();
        recepcionista.setId(perfilId);
        recepcionista.setNome("Ana");

        when(usuarioRepository.findByEmail("ana@example.com")).thenReturn(Optional.of(usuario));
        when(recepcionistaRepository.findByUsuario_Id(usuarioId))
                .thenReturn(Optional.of(recepcionista));

        UsuarioResponse response = service.buscarPorEmail("ana@example.com");

        assertThat(response).isEqualTo(new UsuarioResponse(
                usuarioId, "ana@example.com", "RECEPCIONISTA", "Ana", perfilId));
    }

    private Usuario usuario(UUID id, Role role) {
        Usuario usuario = new Usuario();
        usuario.setId(id);
        usuario.setEmail(switch (role) {
            case ADMIN -> "admin@example.com";
            case RECEPCIONISTA -> "ana@example.com";
            default -> "carlos@example.com";
        });
        usuario.setRole(role);
        return usuario;
    }
}
