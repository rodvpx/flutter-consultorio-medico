# Consultório Médico

Aplicativo Flutter para gerenciamento de pacientes, médicos, recepcionistas e consultas. O app consome a API REST do consultório, autentica com HTTP Basic e usa o papel do usuário para montar as abas e liberar as ações permitidas. A API continua sendo a autoridade final sobre as permissões.

Projeto final da disciplina de Desenvolvimento para Dispositivos Móveis (Flutter), IF Goiano, Campus Urutaí.

## Requisitos

- Flutter 3.50.1 ou versão compatível com Dart 3.14.
- Docker com Compose para executar a API.
- Linux desktop ou emulador Android. O navegador não é recomendado porque a API não configura CORS.

## Como rodar o projeto

O repositório tem duas pastas na raiz: `consultorio-medico-api` (API) e `flutter_consultorio_medico` (app).

### 1. Configurar e subir a API

Na raiz do projeto:

```bash
cd consultorio-medico-api
cp .env.example .env
```

Abra `consultorio-medico-api/.env` e preencha `ADMIN_EMAIL` e `ADMIN_PASSWORD` com o e-mail e a senha do ADMIN que serão usados no login do app. Depois execute o container:

```bash
docker compose up -d --build
```

A API sobe em `http://localhost:8080`. A documentação interativa fica em `http://localhost:8080/swagger-ui/index.html`.

Na primeira inicialização, a API cria o usuário ADMIN a partir do `.env` e também os dados de demonstração: pacientes, médicos, recepcionista e consultas de exemplo. O processo é idempotente, então reiniciar a API não duplica os registros.

Se quiser começar com o banco vazio, use `docker compose down -v` antes de subir a API. Na próxima inicialização, o ADMIN e os dados de demonstração serão criados novamente.

Para acompanhar os logs:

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

### 2. Rodar o app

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

## Usuário de teste

Na primeira inicialização, a API cria o ADMIN com `ADMIN_EMAIL` e `ADMIN_PASSWORD` do `.env` e também os dados de demonstração. Use as contas abaixo:

| Perfil | E-mail | Senha |
| --- | --- | --- |
| ADMIN | valor de `ADMIN_EMAIL` no `.env` | valor de `ADMIN_PASSWORD` no `.env` |
| RECEPCIONISTA | `recepcao@consultorio.local` | `demo123` |
| MEDICO | `medico@consultorio.local` | `demo123` |
| MEDICA | `medica@consultorio.local` | `demo123` |
| PACIENTE | `paciente@consultorio.local` | `demo123` |
| Outros pacientes | `maria@consultorio.local`, `pedro@consultorio.local`, `lucas@consultorio.local` | `demo123` |

As senhas `demo123` são apenas de demonstração. O ADMIN usa a senha definida no `.env`, que não fica no código nem no repositório.

Se preferir não usar os dados de demonstração, entre como ADMIN e cadastre um paciente e um médico pelas abas do app; o e-mail e a senha informados nesses cadastros servem para os outros logins.

## Papéis e abas

- **ADMIN:** abas Pacientes, Médicos, Recepcionistas e Consultas. Gerencia os cadastros, agenda consultas e altera status.
- **RECEPCIONISTA:** abas Pacientes, Médicos e Consultas. Cadastra e edita pacientes, agenda consultas e altera status.
- **MEDICO:** abas Consultas e Pacientes. Vê somente a própria agenda e os dados dos pacientes, sem alterar consultas.
- **PACIENTE:** abas Consultas e Médicos. Vê somente as próprias consultas, em modo de leitura.

O `id` da conta e o `perfilId` do cadastro de domínio são valores diferentes. Ao agendar como recepcionista, o app envia o `perfilId` de `GET /usuario/me` como `recepcionistaId`.

## Estrutura do projeto

```text
Projeto Final Disciplina/
├── consultorio-medico-api/     # API Spring Boot
├── flutter_consultorio_medico/ # aplicativo Flutter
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

A separação segue o MVVM usado em aula: a View não chama a API, o ViewModel guarda o estado e os Services concentram as chamadas HTTP.

## Requisitos obrigatórios do professor

Os caminhos das tabelas abaixo são relativos a `flutter_consultorio_medico/`.

| Requisito | Onde está no código |
| --- | --- |
| Consumo de API | `lib/core/api_client.dart` e `lib/services/*.dart` |
| CRUD completo | ViewModels de paciente, médico e recepcionista e telas de formulário |
| Abas | `lib/views/home_screen.dart` |
| Listas | `lib/views/*/*_list_tab.dart` |
| Estado com Provider | `lib/main.dart`, `context.watch` e `context.read` |
| MVVM | Pastas `models`, `services`, `viewmodels` e `views` |
| Validação | `lib/core/validators.dart` e `Form`/`TextFormField` |

## Conceitos de aula aplicados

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

## Verificações

```bash
flutter analyze
flutter test
flutter build linux --debug
```

Resultado esperado: `flutter analyze` sem erros e sem avisos, testes passando e build concluído.

Na pasta `consultorio-medico-api`, `./mvnw test` executa os testes do backend, incluindo o `DemoDataBootstrapTest`.

As únicas dependências externas são `provider` e `http`. O pacote `material_ui` é a biblioteca oficial do Material no Flutter 3.50.1.

## Possíveis perguntas na apresentação

**Por que usar `context.watch` em alguns lugares e `context.read` em outros?**
`watch` faz o widget ser reconstruído quando o ViewModel muda. É usado para exibir a lista, o carregando e o erro. `read` serve para chamar uma ação sem criar dependência de reconstrução, como carregar, salvar ou sair.

**O que o `notifyListeners()` faz?**
Avisa os widgets que estão observando o `ChangeNotifier` para eles se reconstruírem com o novo estado.

**Por que a View não chama a API diretamente?**
Para manter a separação do MVVM. A View só exibe dados e dispara ações. O ViewModel controla o estado e o Service concentra o HTTP.

**Por que o `Dismissible` usa `confirmDismiss`?**
Porque a exclusão precisa de confirmação e a edição não pode remover o item. O `confirmDismiss` decide se o item realmente sai da lista.

**Como o login funciona?**
O `ApiClient` monta o header `Authorization: Basic ...` com e-mail e senha. O `AuthViewModel` testa as credenciais em `GET /usuario/me`, guarda o usuário e libera a tela inicial.

**Por que usar `perfilId` em vez do `id` da conta?**
O `id` identifica a conta de login. O `perfilId` identifica o cadastro de paciente, médico ou recepcionista. A consulta precisa do ID do cadastro de recepcionista.

**Por que `Navigator.pop(context, true)`?**
O `true` informa para a tela anterior que o formulário salvou. Assim ela mostra o SnackBar de sucesso e atualiza a lista.

**Por que `addPostFrameCallback` no `HomeScreen`?**
Para carregar dados depois do primeiro frame, sem chamar a API dentro do `build`.

**O que acontece se a API estiver parada?**
O `ApiClient` captura o erro de conexão e lança uma `ApiException`. O ViewModel guarda a mensagem e a tela mostra o `ErrorView` com o botão Tentar novamente.

**Como as permissões são aplicadas?**
O app usa o papel do usuário para montar as abas e esconder ações. A API valida novamente cada requisição, então mesmo uma chamada manual sem permissão recebe `403`.

**Como os dados de demonstração são criados?**
A classe `DemoDataBootstrap`, na API, roda na inicialização e procura cada paciente, médico, recepcionista e consulta antes de inserir. Por isso o primeiro boot cria os dados e os próximos não duplicam nada.
