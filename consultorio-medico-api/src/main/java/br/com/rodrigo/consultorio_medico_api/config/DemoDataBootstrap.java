package br.com.rodrigo.consultorio_medico_api.config;

import br.com.rodrigo.consultorio_medico_api.entity.Consulta;
import br.com.rodrigo.consultorio_medico_api.entity.Medico;
import br.com.rodrigo.consultorio_medico_api.entity.Paciente;
import br.com.rodrigo.consultorio_medico_api.entity.Recepcionista;
import br.com.rodrigo.consultorio_medico_api.entity.Role;
import br.com.rodrigo.consultorio_medico_api.entity.Usuario;
import br.com.rodrigo.consultorio_medico_api.repository.ConsultaRepository;
import br.com.rodrigo.consultorio_medico_api.repository.MedicoRepository;
import br.com.rodrigo.consultorio_medico_api.repository.PacienteRepository;
import br.com.rodrigo.consultorio_medico_api.repository.RecepcionistaRepository;
import br.com.rodrigo.consultorio_medico_api.repository.UsuarioRepository;
import org.slf4j.Logger;
import org.slf4j.LoggerFactory;
import org.springframework.beans.factory.annotation.Value;
import org.springframework.boot.ApplicationArguments;
import org.springframework.boot.ApplicationRunner;
import org.springframework.security.crypto.password.PasswordEncoder;
import org.springframework.stereotype.Component;
import org.springframework.transaction.annotation.Transactional;

import java.time.LocalDate;
import java.time.LocalDateTime;
import java.util.Objects;

/**
 * Cria dados fictícios para a apresentação na primeira inicialização.
 *
 * <p>A operação é idempotente: cada cadastro é procurado pelo identificador
 * único (CPF, CRM ou e-mail) antes de ser criado. Assim, reiniciar a API não
 * duplica pacientes, médicos, recepcionistas nem consultas.</p>
 */
@Component
public class DemoDataBootstrap implements ApplicationRunner {

    private static final Logger log = LoggerFactory.getLogger(DemoDataBootstrap.class);
    private static final String SENHA_DEMO = "demo123";

    private final UsuarioRepository usuarioRepository;
    private final PacienteRepository pacienteRepository;
    private final MedicoRepository medicoRepository;
    private final RecepcionistaRepository recepcionistaRepository;
    private final ConsultaRepository consultaRepository;
    private final PasswordEncoder passwordEncoder;
    private final boolean habilitado;

    public DemoDataBootstrap(UsuarioRepository usuarioRepository,
                             PacienteRepository pacienteRepository,
                             MedicoRepository medicoRepository,
                             RecepcionistaRepository recepcionistaRepository,
                             ConsultaRepository consultaRepository,
                             PasswordEncoder passwordEncoder,
                             @Value("${app.demo-data.bootstrap-enabled:true}") boolean habilitado) {
        this.usuarioRepository = usuarioRepository;
        this.pacienteRepository = pacienteRepository;
        this.medicoRepository = medicoRepository;
        this.recepcionistaRepository = recepcionistaRepository;
        this.consultaRepository = consultaRepository;
        this.passwordEncoder = passwordEncoder;
        this.habilitado = habilitado;
    }

    @Override
    @Transactional
    public void run(ApplicationArguments args) {
        if (!habilitado) {
            return;
        }

        Paciente joao = paciente(
                "João Silva", "12345678901", "(64) 99999-4444",
                "Rua das Flores, 123, Urutaí - GO", LocalDate.of(1990, 5, 15),
                Paciente.Genero.MASCULINO, "paciente@consultorio.local");
        Paciente maria = paciente(
                "Maria Oliveira", "23456789012", "(64) 99999-5555",
                "Avenida Central, 456, Urutaí - GO", LocalDate.of(1985, 11, 20),
                Paciente.Genero.FEMININO, "maria@consultorio.local");
        Paciente pedro = paciente(
                "Pedro Santos", "34567890123", "(64) 99999-6666",
                "Rua do Comércio, 789, Urutaí - GO", LocalDate.of(2000, 1, 30),
                Paciente.Genero.MASCULINO, "pedro@consultorio.local");
        Paciente lucas = paciente(
                "Lucas Pereira", "45678901234", "(64) 99999-7777",
                "Rua das Acácias, 321, Urutaí - GO", LocalDate.of(2016, 3, 22),
                Paciente.Genero.MASCULINO, "lucas@consultorio.local");

        Medico carlos = medico(
                "Carlos Mendes", "(64) 99999-2222", "123456",
                Medico.Especialidade.CARDIOLOGIA, LocalDate.of(2022, 3, 15),
                "medico@consultorio.local");
        Medico mariana = medico(
                "Mariana Alves", "(64) 99999-3333", "234567",
                Medico.Especialidade.PEDIATRIA, LocalDate.of(2023, 8, 1),
                "medica@consultorio.local");
        Medico rafael = medico(
                "Rafael Costa", "(64) 99999-8888", "345678",
                Medico.Especialidade.CLINICA_GERAL, LocalDate.of(2021, 2, 10),
                "rafael@consultorio.local");

        Recepcionista ana = recepcionista(
                "Ana Souza", "98765432100", "(64) 99999-1111",
                LocalDate.of(2024, 2, 1), "recepcao@consultorio.local");

        consulta(joao, carlos, ana,
                LocalDate.now().plusDays(2).atTime(9, 0),
                Consulta.StatusConsulta.AGENDADA, null,
                "Consulta de rotina (demonstração).");
        consulta(maria, rafael, ana,
                LocalDate.now().plusDays(3).atTime(10, 30),
                Consulta.StatusConsulta.AGENDADA, null,
                "Avaliação clínica (demonstração).");
        consulta(lucas, mariana, ana,
                LocalDate.now().plusDays(4).atTime(14, 0),
                Consulta.StatusConsulta.AGENDADA, null,
                "Consulta pediátrica (demonstração).");
        consulta(pedro, carlos, ana,
                LocalDate.now().plusDays(5).atTime(15, 0),
                Consulta.StatusConsulta.CANCELADA,
                "Cancelada pelo paciente (demonstração).",
                "Retorno cardiológico (demonstração).");
        consulta(maria, rafael, ana,
                LocalDate.now().plusDays(7).atTime(11, 0),
                Consulta.StatusConsulta.FINALIZADA, null,
                "Consulta de acompanhamento (demonstração).");
    }

    private Paciente paciente(String nome, String cpf, String telefone, String endereco,
                              LocalDate dataNascimento, Paciente.Genero genero, String email) {
        return pacienteRepository.findByCpf(cpf).orElseGet(() -> {
            Paciente paciente = new Paciente();
            paciente.setUsuario(usuario(email, Role.PACIENTE));
            paciente.setCpf(cpf);
            paciente.setNome(nome);
            paciente.setTelefone(telefone);
            paciente.setEndereco(endereco);
            paciente.setDataNascimento(dataNascimento);
            paciente.setGenero(genero);

            Paciente salvo = pacienteRepository.save(paciente);
            log.info("Paciente de demonstração criado: {}", nome);
            return salvo;
        });
    }

    private Medico medico(String nome, String telefone, String crm,
                          Medico.Especialidade especialidade, LocalDate dataContratacao,
                          String email) {
        return medicoRepository.findByCrm(crm).orElseGet(() -> {
            Medico medico = new Medico();
            medico.setUsuario(usuario(email, Role.MEDICO));
            medico.setNome(nome);
            medico.setTelefone(telefone);
            medico.setCrm(crm);
            medico.setEspecialidade(especialidade);
            medico.setDataContratacao(dataContratacao);
            medico.setStatus(true);

            Medico salvo = medicoRepository.save(medico);
            log.info("Médico de demonstração criado: {}", nome);
            return salvo;
        });
    }

    private Recepcionista recepcionista(String nome, String cpf, String telefone,
                                        LocalDate dataContratacao, String email) {
        return recepcionistaRepository.findByCpf(cpf).orElseGet(() -> {
            Recepcionista recepcionista = new Recepcionista();
            recepcionista.setUsuario(usuario(email, Role.RECEPCIONISTA));
            recepcionista.setNome(nome);
            recepcionista.setCpf(cpf);
            recepcionista.setTelefone(telefone);
            recepcionista.setDataContratacao(dataContratacao);
            recepcionista.setStatus(true);

            Recepcionista salvo = recepcionistaRepository.save(recepcionista);
            log.info("Recepcionista de demonstração criado: {}", nome);
            return salvo;
        });
    }

    private void consulta(Paciente paciente, Medico medico, Recepcionista recepcionista,
                          LocalDateTime dataHora, Consulta.StatusConsulta status,
                          String motivoCancelamento, String observacoes) {
        boolean jaExiste = consultaRepository.findByPaciente(paciente).stream()
                .anyMatch(consulta -> Objects.equals(consulta.getObservacoes(), observacoes));
        if (jaExiste) {
            return;
        }

        Consulta consulta = new Consulta();
        consulta.setPaciente(paciente);
        consulta.setMedico(medico);
        consulta.setRecepcionista(recepcionista);
        consulta.setDataHora(dataHora);
        consulta.setStatus(status);
        consulta.setMotivoCancelamento(motivoCancelamento);
        consulta.setObservacoes(observacoes);

        consultaRepository.save(consulta);
        log.info("Consulta de demonstração criada: {}", observacoes);
    }

    private Usuario usuario(String email, Role role) {
        return usuarioRepository.findByEmail(email).orElseGet(() -> {
            Usuario usuario = new Usuario();
            usuario.setEmail(email);
            usuario.setSenha(passwordEncoder.encode(SENHA_DEMO));
            usuario.setRole(role);
            return usuarioRepository.save(usuario);
        });
    }
}
