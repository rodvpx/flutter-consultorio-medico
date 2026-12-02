package br.com.rodrigo.consultorio_medico_api.service;

import br.com.rodrigo.consultorio_medico_api.dto.usuario.UsuarioResponse;
import br.com.rodrigo.consultorio_medico_api.entity.Role;
import br.com.rodrigo.consultorio_medico_api.entity.Usuario;
import br.com.rodrigo.consultorio_medico_api.exception.RecursoNaoEncontradoException;
import br.com.rodrigo.consultorio_medico_api.repository.MedicoRepository;
import br.com.rodrigo.consultorio_medico_api.repository.PacienteRepository;
import br.com.rodrigo.consultorio_medico_api.repository.RecepcionistaRepository;
import br.com.rodrigo.consultorio_medico_api.repository.UsuarioRepository;
import org.springframework.stereotype.Service;
import org.springframework.transaction.annotation.Transactional;

import java.util.UUID;

@Service
public class UsuarioService {

    private final UsuarioRepository usuarioRepository;
    private final PacienteRepository pacienteRepository;
    private final MedicoRepository medicoRepository;
    private final RecepcionistaRepository recepcionistaRepository;

    public UsuarioService(
            UsuarioRepository usuarioRepository,
            PacienteRepository pacienteRepository,
            MedicoRepository medicoRepository,
            RecepcionistaRepository recepcionistaRepository
    ) {
        this.usuarioRepository = usuarioRepository;
        this.pacienteRepository = pacienteRepository;
        this.medicoRepository = medicoRepository;
        this.recepcionistaRepository = recepcionistaRepository;
    }

    @Transactional(readOnly = true)
    public UsuarioResponse buscarPorEmail(String email) {
        Usuario usuario = usuarioRepository.findByEmail(email)
                .orElseThrow(() -> new RecursoNaoEncontradoException("Usuário não encontrado."));
        Role papel = usuario.getRole() != null ? usuario.getRole() : Role.PACIENTE;
        UUID usuarioId = usuario.getId();

        return switch (papel) {
            case ADMIN -> new UsuarioResponse(usuarioId, usuario.getEmail(), papel.name(), null, null);
            case MEDICO -> medicoRepository.findByUsuario_Id(usuarioId)
                    .map(medico -> new UsuarioResponse(
                            usuarioId, usuario.getEmail(), papel.name(), medico.getNome(), medico.getId()))
                    .orElseGet(() -> new UsuarioResponse(usuarioId, usuario.getEmail(), papel.name(), null, null));
            case RECEPCIONISTA -> recepcionistaRepository.findByUsuario_Id(usuarioId)
                    .map(recepcionista -> new UsuarioResponse(
                            usuarioId, usuario.getEmail(), papel.name(), recepcionista.getNome(), recepcionista.getId()))
                    .orElseGet(() -> new UsuarioResponse(usuarioId, usuario.getEmail(), papel.name(), null, null));
            case PACIENTE -> pacienteRepository.findByUsuario_Id(usuarioId)
                    .map(paciente -> new UsuarioResponse(
                            usuarioId, usuario.getEmail(), papel.name(), paciente.getNome(), paciente.getId()))
                    .orElseGet(() -> new UsuarioResponse(usuarioId, usuario.getEmail(), papel.name(), null, null));
        };
    }
}
