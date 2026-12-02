package br.com.rodrigo.consultorio_medico_api.dto.usuario;

import java.util.UUID;

public record UsuarioResponse(
        UUID id,
        String email,
        String papel,
        String nome,
        UUID perfilId
) {
}
