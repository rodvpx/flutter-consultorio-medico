package br.com.rodrigo.consultorio_medico_api.config;

import br.com.rodrigo.consultorio_medico_api.repository.ConsultaRepository;
import br.com.rodrigo.consultorio_medico_api.repository.MedicoRepository;
import br.com.rodrigo.consultorio_medico_api.repository.PacienteRepository;
import br.com.rodrigo.consultorio_medico_api.repository.RecepcionistaRepository;
import br.com.rodrigo.consultorio_medico_api.repository.UsuarioRepository;
import org.junit.jupiter.api.Test;
import org.springframework.beans.factory.annotation.Autowired;
import org.springframework.boot.test.context.SpringBootTest;
import org.springframework.test.annotation.DirtiesContext;
import org.springframework.test.context.ActiveProfiles;

import static org.assertj.core.api.Assertions.assertThat;

@SpringBootTest(properties = {
        "app.demo-data.bootstrap-enabled=true",
        "spring.datasource.url=jdbc:h2:mem:demo_data;MODE=PostgreSQL;DATABASE_TO_LOWER=TRUE;DEFAULT_NULL_ORDERING=HIGH"
})
@ActiveProfiles("test")
@DirtiesContext(classMode = DirtiesContext.ClassMode.AFTER_CLASS)
class DemoDataBootstrapTest {

    @Autowired
    private DemoDataBootstrap demoDataBootstrap;

    @Autowired
    private UsuarioRepository usuarioRepository;

    @Autowired
    private PacienteRepository pacienteRepository;

    @Autowired
    private MedicoRepository medicoRepository;

    @Autowired
    private RecepcionistaRepository recepcionistaRepository;

    @Autowired
    private ConsultaRepository consultaRepository;

    @Test
    void deveCriarDadosDeDemonstracaoEserIdempotente() {
        assertThat(pacienteRepository.count()).isEqualTo(4);
        assertThat(medicoRepository.count()).isEqualTo(3);
        assertThat(recepcionistaRepository.count()).isEqualTo(1);
        assertThat(consultaRepository.count()).isEqualTo(5);
        assertThat(usuarioRepository.findByEmail("paciente@consultorio.local")).isPresent();

        demoDataBootstrap.run(null);

        assertThat(pacienteRepository.count()).isEqualTo(4);
        assertThat(medicoRepository.count()).isEqualTo(3);
        assertThat(recepcionistaRepository.count()).isEqualTo(1);
        assertThat(consultaRepository.count()).isEqualTo(5);
    }
}
