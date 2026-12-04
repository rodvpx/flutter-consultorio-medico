# Consultório Médico

**Aplicativo Flutter para gestão de pacientes, médicos, recepcionistas e consultas**

- **Disciplina:** Programação Avançada II
- **Instituição:** Instituto Federal Goiano — Campus Urutaí
- **Autor:** Rodrigo Simão
- **Repositório:** <https://github.com/rodvpx/flutter-consultorio-medico>
- **API original:** <https://github.com/rodvpx/consultorio-medico-api>

## Sobre o projeto

Aplicativo para auxiliar a rotina administrativa de um consultório médico. O sistema permite autenticar usuários, cadastrar e manter pacientes, médicos e recepcionistas, agendar consultas e acompanhar seus status. A interface se adapta ao papel do usuário — administrador, recepcionista, médico ou paciente — e a API valida as permissões em todas as requisições.

O aplicativo foi implementado em Flutter com o padrão MVVM, gerenciamento de estado com Provider e consumo de uma API REST por meio do pacote `http`.

## Desenvolvimento

### Arquitetura geral

A solução é composta por duas aplicações:

```text
┌─────────────────────────────┐
│ Aplicativo Flutter          │
│ View → ViewModel → Service  │
│ Provider + http             │
└──────────────┬──────────────┘
               │ HTTP Basic / JSON
┌──────────────▼──────────────┐
│ API REST — Spring Boot      │
│ Controller → Service → Repo │
│ Spring Security + JPA       │
└──────────────┬──────────────┘
               │ JDBC
┌──────────────▼──────────────┐
│ PostgreSQL + Flyway         │
└─────────────────────────────┘
```

A API é a autoridade final sobre autenticação, permissões e regras de negócio. O aplicativo não acessa o banco diretamente e não replica regras críticas: ele envia requisições autenticadas e exibe o resultado ao usuário.

### API utilizada

O aplicativo Flutter consome uma **API REST de autoria do próprio autor deste projeto**. A API foi inicialmente desenvolvida e publicada no repositório <https://github.com/rodvpx/consultorio-medico-api> e, para tornar esta entrega reproduzível, sua versão ajustada foi incorporada à pasta `consultorio-medico-api` deste repositório.

Durante o desenvolvimento do aplicativo, foram necessários ajustes na API para adequá-la às necessidades da interface e às regras de acesso do trabalho. Entre esses ajustes estão:

- retorno do `perfilId` em `GET /usuario/me`, permitindo diferenciar o identificador da conta do identificador do cadastro de paciente, médico ou recepcionista;
- criação de `GET /consulta/minhas`, para que médicos e pacientes consultem apenas a própria agenda;
- restrição de listagens e operações conforme o papel autenticado;
- inclusão do telefone no cadastro de médico;
- criação automática e idempotente dos dados de demonstração na primeira inicialização.

A versão original da API permanece disponível no link citado, e a versão usada por este aplicativo está versionada junto ao código do projeto.

### API REST

A API foi implementada com Java 21 e Spring Boot 4.1, utilizando:

- Spring Web para exposição dos endpoints REST;
- Spring Data JPA e Hibernate para persistência;
- PostgreSQL 18 e Flyway para versionamento do esquema;
- Spring Security para autenticação HTTP Basic e autorização por papéis;
- Bean Validation para validação dos dados de entrada;
- MapStruct e Lombok para redução de código repetitivo;
- springdoc-openapi para a documentação interativa no Swagger UI;
- JUnit 5, Mockito, MockMvc, Testcontainers e JaCoCo para testes e cobertura.

Os principais recursos expostos são:

| Recurso | Finalidade |
| --- | --- |
| `/paciente` | Cadastro, atualização, busca e exclusão de pacientes |
| `/medico` | Cadastro, atualização, busca e exclusão de médicos |
| `/recepcionista` | Cadastro, atualização, busca e exclusão de recepcionistas |
| `/consulta` | Agendamento, alteração de status e consulta da agenda |
| `/consulta/minhas` | Agenda própria do médico ou do paciente autenticado |
| `/usuario/me` | Identidade, papel e `perfilId` do usuário autenticado |
| `/historico-medico` | Histórico médico vinculado a uma consulta |
| `/exame-medico` | Exames vinculados a um histórico médico |

O modelo de dados principal é:

```text
Usuario 1---N Paciente / Medico / Recepcionista
Paciente 1---N Consulta N---1 Medico
Consulta 1---N HistoricoMedico N---1 Paciente
HistoricoMedico 1---N ExameMedico
```

O aplicativo desta entrega utiliza os módulos de pacientes, médicos, recepcionistas e consultas. Os módulos de histórico médico e exames estão implementados na API, mas não possuem tela no aplicativo.

### Aplicativo Flutter

O aplicativo foi desenvolvido em Flutter 3.50.1, com Dart 3.14, e utiliza o padrão **MVVM**:

- **Models:** representam os dados e a conversão de/para JSON.
- **Services:** concentram as chamadas HTTP e o tratamento das respostas.
- **ViewModels:** estendem `ChangeNotifier`, mantêm o estado e expõem ações para a interface.
- **Views:** exibem os dados, disparam ações e reagem às mudanças de estado.

As dependências externas são apenas `provider` e `http`. O pacote `material_ui` é a biblioteca oficial do Material para a versão do Flutter utilizada. O roteamento entre telas usa `Navigator`, e o estado compartilhado é disponibilizado com `ChangeNotifierProvider`, `context.watch` e `context.read`.

A interface é montada dinamicamente conforme o papel do usuário:

| Perfil | Abas disponíveis | Permissões principais |
| --- | --- | --- |
| **ADMIN** | Pacientes, Médicos, Recepcionistas e Consultas | Gerencia todos os cadastros, agenda consultas e altera status |
| **RECEPCIONISTA** | Pacientes, Médicos e Consultas | Cadastra e edita pacientes, agenda consultas e altera status |
| **MEDICO** | Consultas e Pacientes | Visualiza a própria agenda e os dados dos pacientes, sem alterar consultas |
| **PACIENTE** | Consultas e Médicos | Visualiza apenas as próprias consultas, em modo de leitura |

O `id` da conta de login e o `perfilId` do cadastro de domínio são valores distintos. Ao agendar uma consulta como recepcionista, o aplicativo envia o `perfilId` obtido em `GET /usuario/me` como `recepcionistaId`.

### Segurança e configuração

A autenticação usa HTTP Basic com sessão stateless. As senhas são armazenadas com BCrypt e não aparecem nas respostas da API. O aplicativo monta o cabeçalho `Authorization: Basic ...` e testa as credenciais em `GET /usuario/me` antes de liberar a tela inicial.

As credenciais administrativas e as configurações do banco ficam em um arquivo `.env`, que não é versionado. O repositório contém apenas o `.env.example` como modelo. O ADMIN inicial é criado na primeira inicialização, somente se o e-mail ainda não existir.

### Dados de demonstração

Para facilitar a avaliação do projeto, a API cria automaticamente dados fictícios na primeira inicialização, por meio da classe `DemoDataBootstrap`. O processo é idempotente: cada paciente, médico, recepcionista e consulta é procurado por CPF, CRM, e-mail ou observação antes da inserção. Assim, reiniciar a API não duplica registros.

São criados:

- 4 pacientes;
- 3 médicos;
- 1 recepcionista;
- 5 consultas, distribuídas entre os status `AGENDADA`, `CANCELADA` e `FINALIZADA`.

A criação pode ser desativada com `DEMO_DATA_BOOTSTRAP_ENABLED=false`. Nos testes automatizados, essa opção já vem desabilitada para manter os cenários isolados.

### Decisões técnicas

- **`context.watch` e `context.read`:** `watch` é usado quando o widget precisa ser reconstruído com as mudanças do ViewModel; `read` é usado para disparar ações sem criar dependência de reconstrução.
- **`notifyListeners()`:** informa aos widgets observadores que o estado mudou, provocando a atualização da interface.
- **View sem acesso direto à API:** a View apenas exibe dados e dispara ações; o ViewModel controla o estado e o Service concentra o HTTP, preservando a separação do MVVM.
- **`Dismissible` com `confirmDismiss`:** a exclusão exige confirmação, e o gesto não pode remover o item antes da resposta do usuário.
- **`Navigator.pop(context, true)`:** o valor `true` informa à tela anterior que o formulário foi salvo, permitindo atualizar a lista e exibir o `SnackBar`.
- **`addPostFrameCallback` no `HomeScreen`:** o carregamento inicial ocorre após o primeiro frame, evitando chamadas à API dentro do `build`.
- **`perfilId` em vez do `id` da conta:** o `id` identifica a conta de login; o `perfilId` identifica o cadastro de paciente, médico ou recepcionista usado nas consultas.

## Resultados

### Funcionalidades implementadas

- Login com validação e feedback de erro.
- Logout com limpeza do estado dos ViewModels.
- Abas e ações adaptadas ao papel do usuário.
- CRUD de pacientes, médicos e recepcionistas.
- Agendamento de consultas e alteração de status.
- Agenda própria para médico e paciente.
- Busca, máscaras de CPF, telefone e datas, e validação de formulários.
- Tratamento de erros de rede com opção de tentar novamente.
- Dados de demonstração criados automaticamente pela API.
- Documentação OpenAPI disponível no Swagger UI.

### Telas do aplicativo

As capturas abaixo foram obtidas durante a validação dos fluxos principais.

<p align="center"><img src="docs/imagens/01-tela-login.png" alt="Tela de login" width="240"> <img src="docs/imagens/02-tela-home-admin.png" alt="Tela inicial do administrador" width="240"> <img src="docs/imagens/03-admin-aba-medicos.png" alt="Aba de médicos do administrador" width="240"></p>

<p align="center"><em>Figura 1 — Login · Figura 2 — Início do ADMIN · Figura 3 — Médicos no ADMIN</em></p>

<p align="center"><img src="docs/imagens/04-admin-aba-recepcionistas.png" alt="Aba de recepcionistas do administrador" width="240"> <img src="docs/imagens/05-admin-aba-consultas.png" alt="Aba de consultas do administrador" width="240"> <img src="docs/imagens/06-admin-cadastro-medico.png" alt="Formulário de cadastro de médico" width="240"></p>

<p align="center"><em>Figura 4 — Recepcionistas no ADMIN · Figura 5 — Consultas no ADMIN · Figura 6 — Cadastro de médico</em></p>

<p align="center"><img src="docs/imagens/07-recepcionista-tela-home.png" alt="Tela inicial da recepcionista" width="240"> <img src="docs/imagens/08-recepcionista-cadastro-paciente.png" alt="Cadastro de paciente pela recepcionista" width="240"> <img src="docs/imagens/09-recepcionista-agendamento-consulta.png" alt="Agendamento de consulta pela recepcionista" width="240"></p>

<p align="center"><em>Figura 7 — Início da RECEPCIONISTA · Figura 8 — Cadastro de paciente · Figura 9 — Agendamento de consulta</em></p>

<p align="center"><img src="docs/imagens/10-recepcionista-aba-consultas.png" alt="Aba de consultas da recepcionista" width="240"> <img src="docs/imagens/11-paciente-tela-home.png" alt="Tela inicial do paciente" width="240"> <img src="docs/imagens/12-medico-tela-home.png" alt="Tela inicial do médico" width="240"></p>

<p align="center"><em>Figura 10 — Consultas da RECEPCIONISTA · Figura 11 — Início do PACIENTE · Figura 12 — Início do MEDICO</em></p>

### Validação

A validação foi realizada em três frentes:

- **Análise estática e formatação:** `dart format` e `flutter analyze` sem erros ou avisos.
- **Testes automatizados:** `flutter test` no aplicativo e `./mvnw test` na API, incluindo o teste `DemoDataBootstrapTest`, que verifica a criação dos dados e a idempotência em uma segunda execução.
- **Testes manuais:** login com cada perfil, navegação entre abas, cadastro, edição, exclusão, agendamento, alteração de status, comportamento com a API indisponível e logout.

Também foi validado o cenário de banco vazio: após `docker compose down -v`, a API recriou o ADMIN e os dados de demonstração, e um novo reinício não duplicou os registros.

## Como executar o projeto

### Requisitos

- Flutter 3.50.1 ou versão compatível com Dart 3.14.
- Docker com Compose para executar a API.
- Linux desktop ou emulador Android. O navegador não é recomendado porque a API não configura CORS.

O repositório possui duas pastas principais: `consultorio-medico-api` (API) e `flutter_consultorio_medico` (aplicativo).

### Configurar e subir a API

Na raiz do projeto:

```bash
cd consultorio-medico-api
cp .env.example .env
```

Edite `consultorio-medico-api/.env` e preencha `ADMIN_EMAIL` e `ADMIN_PASSWORD` com as credenciais do ADMIN que serão usadas no login. Depois execute:

```bash
docker compose up -d --build
```

A API sobe em `http://localhost:8080`. A documentação interativa fica em `http://localhost:8080/swagger-ui/index.html`.

Na primeira inicialização, a API cria o ADMIN definido no `.env` e os dados de demonstração descritos em **Dados de demonstração**. Para acompanhar os logs:

```bash
docker compose logs -f app
```

Para parar a API:

```bash
docker compose down
```

Para apagar também os dados do banco:

```bash
docker compose down -v
```

### Rodar o aplicativo

Em outro terminal, na raiz do projeto:

```bash
cd flutter_consultorio_medico
flutter pub get
flutter run -d linux
```

Para conferir os dispositivos disponíveis, use `flutter devices`.

O endereço da API por plataforma está em `flutter_consultorio_medico/lib/core/api_config.dart`:

- Linux desktop: `http://localhost:8080`.
- Emulador Android: `http://10.0.2.2:8080`.
- Celular físico: trocar manualmente pelo IP do computador na rede.

### Contas de demonstração

Na primeira inicialização, a API cria o ADMIN com as credenciais do `.env` e as contas fictícias abaixo, todas com a senha `demo123`.

| Perfil | E-mail | Nome no aplicativo |
| --- | --- | --- |
| ADMIN | valor de `ADMIN_EMAIL` no `.env` | Administrador |
| RECEPCIONISTA | `recepcao@consultorio.local` | Ana Souza |
| MEDICO | `medico@consultorio.local` | Carlos Mendes |
| MEDICO | `medica@consultorio.local` | Mariana Alves |
| MEDICO | `rafael@consultorio.local` | Rafael Costa |
| PACIENTE | `paciente@consultorio.local` | João Silva |
| PACIENTE | `maria@consultorio.local` | Maria Oliveira |
| PACIENTE | `pedro@consultorio.local` | Pedro Santos |
| PACIENTE | `lucas@consultorio.local` | Lucas Pereira |

O ADMIN usa a senha definida no `.env`, que não fica no código nem no repositório. As senhas `demo123` são exclusivamente para demonstração e avaliação.

Se preferir não usar os dados de demonstração, entre como ADMIN e cadastre um paciente e um médico pelas abas do aplicativo. O e-mail e a senha informados nesses cadastros servem para os demais logins.

### Verificações

No aplicativo:

```bash
cd flutter_consultorio_medico
dart format --output=none --set-exit-if-changed .
flutter analyze
flutter test
flutter build linux --debug
```

Na API:

```bash
cd consultorio-medico-api
./mvnw test
```

Resultado esperado: análise estática sem erros ou avisos, testes passando e build concluído.

## Estrutura do repositório

```text
Projeto Final Disciplina/
├── consultorio-medico-api/     # API Spring Boot
├── flutter_consultorio_medico/ # aplicativo Flutter
├── docs/imagens/               # capturas de tela usadas na documentação
├── .gitignore
└── README.md
```

Dentro de `flutter_consultorio_medico/`:

```text
lib/
├── core/
│   ├── api_client.dart      # HTTP Basic, timeout e tratamento de erros
│   ├── api_config.dart      # URL da API e usuário fictício do PUT
│   ├── api_exception.dart   # erro de API com status e erros por campo
│   ├── formatters.dart      # máscaras de CPF, telefone e datas
│   └── validators.dart      # validações dos formulários
├── models/                  # modelos tipados e conversão JSON
├── services/                # chamadas às rotas da API
├── viewmodels/              # estado compartilhado com ChangeNotifier
└── views/
    ├── consultas/           # aba, card e formulário de consulta
    ├── medicos/             # aba, card e formulário de médico
    ├── pacientes/           # aba, card e formulário de paciente
    ├── recepcionistas/      # aba, card e formulário de recepcionista
    ├── widgets/             # estados de carregando, erro e vazio
    ├── home_screen.dart     # abas por papel e cabeçalho da sessão
    └── login_screen.dart    # login com validação
```

## Requisitos da disciplina atendidos

Os caminhos da tabela são relativos a `flutter_consultorio_medico/`.

| Requisito | Onde está no código |
| --- | --- |
| Consumo de API | `lib/core/api_client.dart` e `lib/services/*.dart` |
| CRUD completo | ViewModels de paciente, médico e recepcionista e telas de formulário |
| Abas | `lib/views/home_screen.dart` |
| Listas | `lib/views/*/*_list_tab.dart` |
| Estado com Provider | `lib/main.dart`, `context.watch` e `context.read` |
| MVVM | Pastas `models`, `services`, `viewmodels` e `views` |
| Validação | `lib/core/validators.dart` e `Form`/`TextFormField` |

## Conceitos aplicados

| Conceito | Onde aparece |
| --- | --- |
| Consumo de API com `http` | `lib/core/api_client.dart` e `lib/services/*.dart` |
| CRUD completo | ViewModels de paciente, médico e recepcionista; formulários em `lib/views` |
| Abas com `DefaultTabController` | `lib/views/home_screen.dart` |
| Listas com `ListView.separated` | `lib/views/*/*_list_tab.dart` |
| Estado com Provider | `lib/main.dart`, `ChangeNotifierProvider`, `Consumer`, `context.read` e `context.watch` |
| MVVM | Pastas `models`, `services`, `viewmodels` e `views` |
| Validação com `Form` e `TextFormField` | `lib/core/validators.dart` e telas de formulário |
| `StatefulWidget` e ciclo de vida | Telas de formulário e abas com busca; `initState` e `dispose` |
| `TextEditingController` com `dispose()` | Formulários e campos de busca |
| Callbacks entre widgets | Cards que abrem formulários e confirmam exclusão |
| `Navigator.push` e `Navigator.pop` | Funções `abrirFormulario...` e retorno `true` após salvar |
| `SnackBar` para feedback | Cards e formulários |
| `FloatingActionButton` | Abas de pacientes, médicos, recepcionistas e consultas |
| `Dismissible` com `confirmDismiss` | Cards de paciente, médico e recepcionista |
| Editar e excluir por gesto, sem duplicados | Cards com `Dismissible` e ViewModels com verificação de CPF/CRM |
| Máscaras e formatação | `lib/core/formatters.dart` |
| `FutureBuilder` não usado | O ViewModel expõe `isLoading` e `errorMessage` |
| `setState` apenas para estado local | Visibilidade da senha, dropdowns e seleção de paciente |
| Tratamento de erro de rede | `lib/core/api_exception.dart` e `ErrorView` |
| Autenticação HTTP Basic | `lib/core/api_client.dart` e `AuthViewModel` |
| Permissões por papel | `lib/models/usuario.dart` e a API |
