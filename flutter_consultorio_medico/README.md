# Consultório Médico

Aplicativo Flutter para gerenciamento de pacientes, médicos, recepcionistas e consultas. A API usa HTTP Basic e define as permissões; o app consulta `GET /usuario/me` para exibir as abas e ações compatíveis com o papel autenticado.

## Requisitos

- Flutter 3.50.1 ou compatível com Dart 3.14.
- API do consultório ativa em `http://localhost:8080`.
- Emulador Android ou Linux desktop. O endereço da API por plataforma fica em `lib/core/api_config.dart`.

## Executar

Inicie a API seguindo `../consultorio-medico-api/README.md`. Depois, na pasta deste app:

```bash
flutter pub get
flutter run -d linux
```

Para emulador Android, use `flutter run -d <id-do-dispositivo>`. A base URL do emulador Android é `http://10.0.2.2:8080`.

## Papéis

- **ADMIN:** gerencia pacientes, médicos e recepcionistas; agenda consultas e altera status.
- **RECEPCIONISTA:** cadastra e edita pacientes; agenda consultas e altera status. Pode consultar médicos, sem ações de edição.
- **MEDICO:** consulta pacientes e médicos, vê somente a própria agenda e não altera consultas.
- **PACIENTE:** consulta médicos e vê somente as próprias consultas, em modo de leitura.

O ID da conta e o ID do cadastro de perfil são valores diferentes. O app usa `perfilId` de `/usuario/me` como `recepcionistaId` ao agendar uma consulta como recepcionista. A API continua validando cada ação com suas regras de autorização.

## Estrutura

- `lib/models`: modelos e conversão JSON.
- `lib/services`: chamadas à API.
- `lib/viewmodels`: estado compartilhado com `ChangeNotifier`.
- `lib/views`: login, abas, listas e formulários.
- `lib/core`: cliente HTTP, configuração e validadores.

## Verificações

```bash
flutter analyze
flutter test
flutter build linux --debug
```

Dependências externas do app: `provider` e `http`.
