# Consultório Médico API

[![CI](https://github.com/rodvpx/consultorio-medico-api/actions/workflows/ci.yml/badge.svg)](https://github.com/rodvpx/consultorio-medico-api/actions/workflows/ci.yml)

API REST para gestão de um consultório médico: pacientes, médicos, recepcionistas, consultas, histórico médico e exames. Projeto de portfólio com autenticação HTTP Basic, autorização por papéis, migrations com Flyway, testes automatizados e documentação OpenAPI.

## Stack

- Java 21 e Spring Boot 4.1
- Spring Web, Spring Data JPA, Spring Security e Bean Validation
- PostgreSQL 17, Flyway e Hibernate
- MapStruct e Lombok
- JUnit 5, Mockito, MockMvc, Spring Security Test e JaCoCo
- Testcontainers 2 com PostgreSQL 17
- Maven Wrapper, Docker e Docker Compose
- springdoc-openapi (Swagger UI)

## Modelo de dados

- `Usuario`: credenciais e papel (`ADMIN`, `MEDICO`, `RECEPCIONISTA`, `PACIENTE`).
- `Paciente`: dados pessoais, CPF único e usuário associado.
- `Medico`: CRM único, especialidade e usuário associado.
- `Recepcionista`: CPF único e usuário associado.
- `Consulta`: paciente, médico, recepcionista, data/hora e status.
- `HistoricoMedico`: paciente, médico, consulta, diagnóstico e prescrição.
- `ExameMedico`: exame vinculado a um histórico médico.

```text
Usuario 1---N Paciente / Medico / Recepcionista
Paciente 1---N Consulta N---1 Medico
Consulta 1---N HistoricoMedico N---1 Paciente
HistoricoMedico 1---N ExameMedico
```

## Como rodar

Pré-requisito: Docker com Compose.

```bash
cp .env.example .env
# edite o .env e troque as senhas
docker compose up -d --build
```

A API sobe em `http://localhost:8080`. A documentação interativa fica em `http://localhost:8080/swagger-ui/index.html`.

Na primeira inicialização, a API cria o ADMIN configurado no `.env` e os dados de demonstração descritos abaixo. O processo é idempotente: reiniciar a API não duplica os registros.

Para parar:

```bash
docker compose down
```

Para recriar o banco do zero (apaga os dados):

```bash
docker compose down -v
```

## Variáveis de ambiente

| Variável | Uso |
| --- | --- |
| `POSTGRES_DB` | Nome do banco criado pelo container |
| `POSTGRES_USER` | Usuário do PostgreSQL |
| `POSTGRES_PASSWORD` | Senha do PostgreSQL |
| `ADMIN_EMAIL` | E-mail do primeiro usuário ADMIN |
| `ADMIN_PASSWORD` | Senha do primeiro usuário ADMIN |
| `DEMO_DATA_BOOTSTRAP_ENABLED` | Cria os dados de demonstração na primeira inicialização (`true` por padrão) |

O `.env` não é versionado. Use o `.env.example` como modelo. O ADMIN inicial é criado na primeira inicialização apenas se o e-mail ainda não existir. Depois disso, novos recepcionistas e médicos são cadastrados por um ADMIN.

## Dados de demonstração

Na primeira inicialização, a classe `DemoDataBootstrap` cria pacientes, médicos, uma recepcionista e consultas de exemplo. Ela procura cada registro pelo CPF, CRM ou e-mail antes de inserir, então a operação pode rodar em todo boot sem duplicar dados. Para desativar, defina `DEMO_DATA_BOOTSTRAP_ENABLED=false`.

| Perfil | E-mail | Senha |
| --- | --- | --- |
| RECEPCIONISTA | `recepcao@consultorio.local` | `demo123` |
| MEDICO | `medico@consultorio.local` | `demo123` |
| MEDICA | `medica@consultorio.local` | `demo123` |
| PACIENTE | `paciente@consultorio.local` | `demo123` |
| Outros pacientes | `maria@consultorio.local`, `pedro@consultorio.local`, `lucas@consultorio.local` | `demo123` |

O ADMIN usa `ADMIN_EMAIL` e `ADMIN_PASSWORD` do `.env`. As senhas `demo123` são apenas para demonstração e não devem ser usadas em produção.

## Autenticação e permissões

A API usa HTTP Basic com sessão stateless. As senhas são armazenadas com BCrypt e nunca aparecem nas respostas.
`GET /usuario/me` retorna o ID da conta, e-mail, papel e, quando há cadastro associado, nome e `perfilId`. O `perfilId` é distinto do ID da conta e é usado como `recepcionistaId` ao agendar uma consulta.

Papéis:

- `ADMIN`: administra usuários e acessa todos os recursos.
- `RECEPCIONISTA`: cadastra e consulta pacientes, agenda consultas e altera status.
- `MEDICO`: consulta médicos e pacientes, vê somente as próprias consultas e acessa históricos com exames; pode criar históricos e exames.
- `PACIENTE`: vê somente as próprias consultas, sem permissões administrativas.

### Matriz de permissões

| Recurso | Endpoint | Papéis |
| --- | --- | --- |
| Recepcionista | `POST /recepcionista/cadastro` | ADMIN |
| Recepcionista | `PUT /recepcionista/atualizar/{id}` | ADMIN |
| Recepcionista | `GET /recepcionista/busca/{cpf}` e `/busca/all` | ADMIN |
| Recepcionista | `DELETE /recepcionista/delete/{id}` | ADMIN |
| Médico | `POST /medico/cadastro` | ADMIN |
| Médico | `PUT /medico/atualizar/{id}` | ADMIN |
| Médico | `DELETE /medico/delete/{id}` | ADMIN |
| Médico | `GET /medico/busca/{nome}`, `/busca/crm/{crm}`, `/busca/all` | Qualquer usuário autenticado |
| Paciente | `POST /paciente/cadastro` | ADMIN, RECEPCIONISTA |
| Paciente | `PUT /paciente/atualizar/{id}` | ADMIN, RECEPCIONISTA |
| Paciente | `GET /paciente/busca/{cpf}` e `/busca/all` | ADMIN, RECEPCIONISTA, MEDICO |
| Paciente | `DELETE /paciente/delete/{id}` | ADMIN |
| Consulta | `POST /consulta/agendar` | ADMIN, RECEPCIONISTA |
| Consulta | `PUT /consulta/status/{id}` | ADMIN, RECEPCIONISTA |
| Consulta | `GET /consulta/paciente/{pacienteId}` | ADMIN, RECEPCIONISTA |
| Consulta | `GET /consulta/minhas` | MEDICO, PACIENTE (somente consultas do perfil autenticado) |
| Usuário | `GET /usuario/me` | Qualquer usuário autenticado |
| Histórico | `POST /historico-medico/criar/{pacienteId}/{medicoId}/{consultaId}` | MEDICO, ADMIN |
| Histórico | `GET /historico-medico/paciente/{pacienteId}` | MEDICO, ADMIN |
| Histórico | `POST /historico-medico/adicionar-exame/{historicoMedicoId}` (obsoleto) | MEDICO, ADMIN |
| Exame | `POST /exame-medico/adicionar/{historicoMedicoId}` (canônico) | MEDICO, ADMIN |

As rotas de Swagger (`/swagger-ui/**` e `/v3/api-docs/**`) são públicas. Todas as demais exigem autenticação.

## Endpoints

| Método | Rota | Descrição |
| --- | --- | --- |
| POST | `/recepcionista/cadastro` | Cadastra recepcionista |
| PUT | `/recepcionista/atualizar/{id}` | Atualiza recepcionista |
| GET | `/recepcionista/busca/{cpf}` | Busca recepcionista por CPF |
| GET | `/recepcionista/busca/all` | Lista recepcionistas |
| DELETE | `/recepcionista/delete/{id}` | Exclui recepcionista |
| POST | `/medico/cadastro` | Cadastra médico |
| PUT | `/medico/atualizar/{id}` | Atualiza médico |
| GET | `/medico/busca/{nome}` | Busca médicos por nome |
| GET | `/medico/busca/crm/{crm}` | Busca médico por CRM |
| GET | `/medico/busca/all` | Lista médicos |
| DELETE | `/medico/delete/{id}` | Exclui médico |
| POST | `/paciente/cadastro` | Cadastra paciente |
| PUT | `/paciente/atualizar/{id}` | Atualiza paciente |
| GET | `/paciente/busca/{cpf}` | Busca paciente por CPF |
| GET | `/paciente/busca/all` | Lista pacientes |
| DELETE | `/paciente/delete/{id}` | Exclui paciente |
| POST | `/consulta/agendar` | Agenda consulta |
| PUT | `/consulta/status/{id}` | Altera status da consulta |
| GET | `/consulta/paciente/{pacienteId}` | Lista consultas do paciente |
| GET | `/usuario/me` | Retorna a identidade do usuário autenticado |
| POST | `/historico-medico/criar/{pacienteId}/{medicoId}/{consultaId}` | Cria histórico |
| GET | `/historico-medico/paciente/{pacienteId}` | Lista históricos do paciente com exames |
| POST | `/historico-medico/adicionar-exame/{historicoMedicoId}` | Adiciona exame ao histórico (obsoleto, use a rota canônica abaixo) |
| POST | `/exame-medico/adicionar/{historicoMedicoId}` | Adiciona exame ao histórico (rota canônica) |

Exemplos de payloads, respostas, enums e formato de erro: [docs/api.md](docs/api.md).

## Fluxo de exemplo com curl

O exemplo usa `jq` para extrair os IDs retornados.

```bash
BASE=http://localhost:8080
ADMIN=admin@consultorio.local:troque_esta_senha_admin

# 1. Cadastra uma recepcionista como ADMIN
RECEP=$(curl -s -u "$ADMIN" -H 'Content-Type: application/json' \
  -d '{"cpf":"98765432100","nome":"Ana","telefone":"(11) 91234-5678","dataContratacao":"2023-01-01","status":true,"usuario":{"email":"ana@consultorio.local","senha":"123456"}}' \
  "$BASE/recepcionista/cadastro")
RECEP_ID=$(echo "$RECEP" | jq -r '.id')

# 2. Cadastra um paciente como recepcionista
PAC=$(curl -s -u ana@consultorio.local:123456 -H 'Content-Type: application/json' \
  -d '{"nome":"João","cpf":"12345678901","telefone":"(11) 91234-5678","dataNascimento":"1990-01-01","genero":"MASCULINO","usuario":{"email":"joao@consultorio.local","senha":"123456"}}' \
  "$BASE/paciente/cadastro")
PAC_ID=$(echo "$PAC" | jq -r '.id')

# 3. Cadastra um médico como ADMIN
MED=$(curl -s -u "$ADMIN" -H 'Content-Type: application/json' \
  -d '{"nome":"Dr. Carlos","telefone":"(11) 91234-5678","crm":"123456","especialidade":"CARDIOLOGIA","dataContratacao":"2023-01-01","status":true,"usuario":{"email":"carlos@consultorio.local","senha":"123456"}}' \
  "$BASE/medico/cadastro")
MED_ID=$(echo "$MED" | jq -r '.id')

# 4. Agenda uma consulta como recepcionista
curl -u ana@consultorio.local:123456 -H 'Content-Type: application/json' \
  -d "{\"pacienteId\":\"$PAC_ID\",\"medicoId\":\"$MED_ID\",\"recepcionistaId\":\"$RECEP_ID\",\"dataHora\":\"2026-12-01T10:00:00\",\"observacoes\":\"Primeira consulta\"}" \
  "$BASE/consulta/agendar"
```

## Testes e cobertura

Suíte rápida, sem Docker (H2 em memória, Flyway desabilitado no perfil `test`):

```bash
./mvnw test
```

Suíte completa, com Docker (inclui o teste de migrations contra PostgreSQL 17 real):

```bash
./mvnw clean verify
```

O `verify` executa os testes unitários e de segurança com MockMvc, roda o `FlywayMigrationIT` pelo Failsafe e gera o relatório JaCoCo em `target/site/jacoco/index.html`. O teste de integração usa Testcontainers, sobe um PostgreSQL 17, aplica as migrations e valida o schema com `ddl-auto: validate`.

Sem Docker, o `FlywayMigrationIT` é ignorado automaticamente (`@Testcontainers(disabledWithoutDocker = true)`) e o restante da suíte continua passando com H2. O CI do GitHub Actions roda em `ubuntu-latest`, que já tem Docker, então a validação real das migrations acontece a cada push e pull request.

Na última execução desta versão, a cobertura foi de 99,0% de linhas, 92,0% de branches e 99,2% de instruções (397 de 401 linhas, 46 de 50 branches e 2038 de 2054 instruções). Classes geradas pelo MapStruct, como `*MapperImpl`, ficam fora do relatório do JaCoCo. O JaCoCo não impõe mínimo obrigatório no build, os números servem como referência do estado atual.

## Banco de dados e migrations

O schema é versionado pelo Flyway em `src/main/resources/db/migration`. O Hibernate está em `ddl-auto: validate`, então a aplicação não altera o schema sozinha. O projeto é novo e não usa baseline: se o banco já tiver tabelas sem o histórico do Flyway, a inicialização falha de forma explícita em vez de pular a V1. Se o schema local estiver divergente, recrie o volume com `docker compose down -v`.

## Transações

As operações de escrita que gravam mais de uma entidade rodam em uma única transação do Spring. É o caso de paciente, médico e recepcionista, que salvam o `Usuario` e depois a entidade de domínio: se a segunda gravação falhar, o `Usuario` é revertido e o e-mail não fica bloqueado. As validações de duplicidade de CPF, CRM e e-mail acontecem antes de qualquer gravação. Consulta, histórico médico e exame também usam transação nas escritas, e as leituras usam `@Transactional(readOnly = true)`.

## Segurança

- HTTP Basic em toda requisição, sem sessão no servidor (`SessionCreationPolicy.STATELESS`).
- CSRF desativado porque a API é stateless e não usa cookies de sessão. Isso é aceitável para Basic Auth em API, mas exige HTTPS em produção. Se a autenticação passar a usar cookies, o CSRF deve ser reativado.
- JWT e refresh token estão fora do escopo deste projeto.
- Erros de autenticação e autorização retornam JSON padronizado com status 401 ou 403.
- O hash de senha não é exposto em nenhum DTO de resposta.

## Dados sensíveis e LGPD

O sistema armazena dados pessoais e dados de saúde, como CPF, endereço, telefone, diagnóstico, prescrição e resultados de exames. Esses dados são classificados como dados pessoais sensíveis pela LGPD (Lei 13.709/2018) e exigem cuidado proporcional ao risco.

Este é um projeto de estudo e portfólio. Ele não deve ser usado em produção real com dados de pacientes sem medidas adicionais de segurança, privacidade e conformidade.

O que o projeto já faz:

- Senhas armazenadas apenas como hash BCrypt.
- Acesso por papéis (`ADMIN`, `MEDICO`, `RECEPCIONISTA`, `PACIENTE`), com autorização nos endpoints.
- Respostas e DTOs sem senha ou hash.
- Credenciais do banco e do ADMIN inicial vindas de variáveis de ambiente, fora do versionamento.
- Schema versionado pelo Flyway e validado contra as entidades.

O que falta para um uso real:

- TLS/HTTPS obrigatório e criptografia em repouso no banco e nos backups.
- Auditoria de acesso e de alterações em dados de saúde.
- Base legal e registro de consentimento quando aplicável.
- Política de retenção, descarte seguro e minimização de dados.
- Controle de acesso mais granular, revisão periódica de permissões e resposta a incidentes.
- Anonimização ou uso de dados sintéticos em ambientes de teste e demonstração.
- Encarregado de proteção de dados (DPO) e processos de atendimento aos titulares.

Nunca use dados reais de pacientes neste projeto.

## Estrutura

```text
src/main/java/br/com/rodrigo/consultorio_medico_api/
├── config/       # segurança, OpenAPI e ADMIN inicial
├── controller/   # endpoints REST
├── dto/          # requests e responses
├── entity/       # entidades JPA e enum de papel
├── exception/    # exceções e tratamento global
├── mapper/       # MapStruct
├── repository/   # Spring Data JPA
└── service/      # regras de negócio e UserDetailsService
```

Documentação detalhada da API: [docs/api.md](docs/api.md).
