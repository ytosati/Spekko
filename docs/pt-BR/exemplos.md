# Exemplos

Como o Spekko fica na prática, do primeiro comando à fatia mergeada, em sete
tipos de projeto. Os trechos são resumidos. Os formatos exatos estão em
[`reference/formats.md`](../../reference/formats.md). Os artefatos aparecem em
inglês, como no [original](../examples.md). Num projeto real, eles saem no
idioma definido em `language.artifacts`.

| Exemplo | Tipo | Preset e packs |
|---|---|---|
| [Quick start: um encurtador de links](#quick-start-um-encurtador-de-links) | greenfield | `product` |
| [Projeto de estudo: perguntas sobre suas notas (RAG)](#greenfield-projeto-de-estudo-com-rag) | greenfield | `personal` + `ai` |
| [SaaS comercial: gestor de tarefas para times](#greenfield-um-saas-comercial) | greenfield | `commercial` (`security`, `data`, `delivery`) |
| [Ferramenta de linha de comando](#greenfield-uma-ferramenta-de-linha-de-comando) | greenfield | `personal` ou `product` |
| [API REST legada sem specs](#brownfield-uma-api-rest-legada) | brownfield | `product` ou `commercial` |
| [Funcionalidade com LLM num app existente](#brownfield-uma-funcionalidade-com-llm-num-app-existente) | brownfield | adiciona `ai` depois |
| [Projeto com uma spec grande](#brownfield-um-projeto-com-uma-spec-grande) | brownfield | qualquer |

---

## Quick start: um encurtador de links

Um repositório novo, só com um README. Objetivo: a pessoa cola um link longo e
recebe um curto.

### 1. Setup

```
/spekko:init
```

O Spekko encontra um repositório vazio e abre com uma orientação curta: o
que o setup vai escrever, que cada pergunta tem uma resposta recomendada, e
que tudo pode ser mudado depois. Antes da primeira pergunta, mostra o que
cada preset significa:

```
Preset      Em palavras simples                                   Escolha quando
personal    o processo mais leve: você aprova um plano e testa o    algo para você, estudo;
            resultado; cada demo explica como funciona            ferramentas pequenas
product     a IA segue as próprias recomendações e para para      produto em desenvolvimento
            você aprovar cada plano e cada demo
commercial  checagens rígidas, regras de segurança, dados e       usuários, pagamentos, dados
            entrega, CI; a IA pergunta antes de cada push         pessoais, deploy
```

Depois, uma rodada de perguntas:

```
1. Preset: product (recomendado: o repositório é novo, sem deploy nem usuários ainda).
   Ou personal, commercial, ou custom (perfil, controle e Git um por um).
2. Stack: nada detectado. Linguagens e frameworks?        → TypeScript, Fastify, SQLite
3. Versão: completa (todas as opções, todo o detalhe) ou simplificada (uma ou duas perguntas,
   palavras do dia a dia; mantenha git, code ou advanced se quiser)? Tutorial? → completa, sim
4. O objetivo em duas frases, os usuários e o que fica fora do escopo.
```

Ele escreve `spekko/`, adiciona um bloco ao `CLAUDE.md`, configura as
permissões, faz commit de tudo em `chore/setup-spekko` e propõe o PR. Como o
tutorial está ligado, termina com um tour curto:

```
Tutorial
- Criados: spekko/product.md (objetivo e escopo), constitution.md (regras que não se
  dobram), roadmap.md (milestones, Now / Next / Later / Done), config.yaml (como o Spekko funciona aqui) …
- Leia primeiro: product.md e constitution.md. Corrija o que estiver errado.
- O ciclo: Shape ▸ G1 · Build · Prove · G2 · Close
- Próximo: faça o merge do PR de setup e rode /spekko:shape. A primeira fatia é um
  walking skeleton: POST /links devolve um código, GET /<código> redireciona.
```

Faça o merge. O roadmap agora tem a primeira milestone e o percurso até ela,
ainda sem tarefas:

```markdown
## Milestones
- M1 Short links — active — exit: a person shortens a link, shares it and sees how often it was opened
  Route (provisional; tasks come from /spekko:shape):
  - [ ] S1 Walking skeleton — a long link becomes a short one that redirects — `/spekko:shape`
  - [ ] S2 Custom codes — a person picks the short code — `/spekko:shape custom codes`
  - [ ] S3 Click count — a person sees how many times a link was opened — `/spekko:shape click count`
## Next
- S1 Walking skeleton (M1)
- S2 Custom codes (M1)
```

O percurso é a linha-guia: o `/spekko:shape` sem ideia pega o primeiro item
aberto, e cada close revisa o resto.

### 2. Shape da primeira fatia

```
/spekko:shape
```

A primeira fatia de um projeto novo é o *walking skeleton*: o caminho mais
fino pela stack real, já com testes e CI rodando. O Spekko cria a branch
`slice/s1-walking-skeleton`, escreve o arquivo da fatia e a primeira spec, e
mostra o plano:

```markdown
# S1: Walking skeleton

Status: shaping · Branch: slice/s1-walking-skeleton · Capabilities: LINK

## Goal
A long link becomes a short one that redirects, end to end.

## Demo
POST /links with a URL returns a short code; GET /<code> redirects to the URL.

## Spec delta
### ADDED
- LINK-R1, LINK-AC1 (specs/links.md): a valid URL gets a short code
- LINK-R2, LINK-AC2 (specs/links.md): a short code redirects to its URL

## Tasks
### Lane: api
- [ ] S1-T1: project, test runner and CI — Covers: none (chore) — Done when: `npm test` passes in CI
- [ ] S1-T2: create a short link — Covers: LINK-AC1 — Done when: the test passes
- [ ] S1-T3: redirect — Covers: LINK-AC2 — Done when: the test passes
```

A spec que ele começou, `spekko/specs/links.md`:

```markdown
# Links

Prefix: LINK · Status: draft · Owner area: api

## Rules
- LINK-R1: A valid http or https URL gets a short code of 7 characters.
- LINK-R2: Visiting a short code redirects to its URL.

## Acceptance criteria
- LINK-AC1 (LINK-R1): Given "https://example.com/a/long/path", when it is shortened, then a 7-character code is returned.
- LINK-AC2 (LINK-R2): Given a saved code, when it is visited, then the answer is a redirect to its URL.
```

Aprove com "ok", ou corrija em palavras simples ("os códigos devem ter 6
caracteres"). Só o que mudou é mostrado de novo.

### 3. Build e prova

```
/spekko:build
```

O agente constrói cada tarefa, roda o portão rápido (testes, type check, lint)
antes de cada commit, com um rodapé como `Refs: S1-T2`, e faz push da branch da
fatia. Depois revisa a fatia inteira, sobe o servidor, chama a API ele mesmo e
entrega um guia de demo:

```
Guia de demo, S1 Walking skeleton
1. npm run dev
2. curl -X POST localhost:3000/links -d '{"url":"https://example.com/a/long/path"}'
   → {"code":"k3J9aQz"}
3. curl -i localhost:3000/k3J9aQz   → 302, Location: https://example.com/a/long/path
Decisões tomadas: [ASSUMED] os códigos usam só letras e dígitos.
```

### 4. Aceitar ou ajustar, e fechar

Teste. Se algo estiver errado, mande todas as notas de uma vez:

```
/spekko:adjust URL inválida deve responder 400 com mensagem, não 500
```

Quando estiver certo:

```
/spekko:close
```

As specs são reconciliadas com o que foi construído, os testes são ligados aos
IDs, o `spekko-lint` checa a estrutura, a S1 é marcada no percurso, o resto
dele é revisado com o que foi aprendido e o PR é aberto. Faça o merge. O
próximo `/spekko:shape` registra a S1 como concluída e pega a S2, o próximo
item do percurso.

O walking skeleton mexe em todas as camadas de uma vez, então o shape pode
ter dado a ele um orçamento próprio: `Budget: 900 lines — first route,
storage, CI and test setup in one slice`, aprovado no G1 junto com o resto do
plano. As fatias seguintes ficam dentro das 600 linhas revisáveis padrão
(lockfiles não contam).

---

## Greenfield: projeto de estudo com RAG

Um projeto pessoal para aprender RAG (*retrieval-augmented generation*): fazer
perguntas sobre suas notas em Markdown e receber respostas com as fontes. O
`pyproject.toml` cita `llama-index` e `openai`.

### Setup

O `/spekko:init` detecta um projeto de LLM e propõe o preset `personal` com o pack
`ai`:

```
1. Preset: personal (processo lite, guias de demo que explicam o código). OK?  → sim, com controle auto
2. Pack ai detectado (llama-index, openai). Comando de avaliação? Ele chama uma API paga: perguntar antes de cada execução?
3. Tipo de demo: model (métricas antes e depois) ou cli?
4. Dados brutos para proteger do agente?                    → data/raw/
```

O que importa em `spekko/config.yaml`:

```yaml
project:
  preset: personal
packs:
  - ai
profile: lite
control:
  level: auto
  ask_on:
    - paid-eval
commands:
  test:
    - "pytest -q"
  eval:
    - run: "python -m evals.run --suite notes-qa"
      paid: true
demo:
  kind: model
prove:
  explain: true
protected_paths:
  - .env
  - data/raw/
evals:
  paths: [evals/]
  report: evals/report.json
tracked:
  datasets:
    - id: notes-qa-v1
      path: evals/notes-qa-v1.jsonl
      version: "sha256:..."
  prompts:
    - id: answer
      path: prompts/answer.md
      version: "sha256:..."
```

### Fatias

- **S1, walking skeleton:** `notes ask "what is a vector store?"` imprime uma
  resposta e a nota de onde ela veio. É checado com um critério
  Given/When/Then simples, ainda sem métricas.
- **S2, medir a recuperação:** agora o comportamento é medido, então os
  critérios viram métricas sobre um conjunto de avaliação declarado:

```markdown
- NOTES-AC3 (NOTES-R2): metric recall@5 >= 0.80 on eval "notes-qa-v1"
- NOTES-AC4 (NOTES-R3): metric faithfulness >= 0.85 on eval "notes-qa-v1"
```

Como o controle é `auto`, o `/spekko:shape` aprova o próprio plano e segue
direto para o build. Use `--guided` numa execução quando quiser revisar o
plano antes. A avaliação é portão lento: roda no Prove e no Close, nunca por
commit. Como é paga, o Spekko pergunta uma vez antes de rodar. Os resultados
ficam no arquivo da fatia:

```markdown
## Eval results
| Run | AC | Metric | Value | Threshold | Result | Dataset version | Date |
|---|---|---|---|---|---|---|---|
| prove-1 | NOTES-AC3 | recall@5 | 0.72 | 0.80 | fail | sha256:9f2c… | 2026-12-10 |
| prove-2 | NOTES-AC3 | recall@5 | 0.83 | 0.80 | pass | sha256:9f2c… | 2026-12-10 |
| prove-2 | NOTES-AC4 | faithfulness | 0.88 | 0.85 | pass | sha256:9f2c… | 2026-12-10 |
```

Entre as duas rodadas, o agente mudou o tamanho dos chunks, adicionou um
reranker e registrou as duas coisas em "Decisions taken". Se a métrica
continuasse abaixo do limite depois de `limits.eval_rounds` tentativas, ele
pararia e mostraria os resultados. Ele nunca baixa um limite nem troca o
conjunto de avaliação para passar.

Como `prove.explain` está ligado, o guia de demo termina com uma seção "How it
works": o caminho de uma pergunta (embedding, os 5 melhores chunks, rerank,
prompt, resposta), o que recall@5 e faithfulness medem, e quais arquivos ler.

---

## Greenfield: um SaaS comercial

Um gestor de tarefas para times, vendido por assinatura: Next.js, PostgreSQL
com Prisma, autenticação, Docker e GitHub Actions.

### Setup

O `/spekko:init` encontra autenticação, migrações e um Dockerfile, e propõe
`commercial`:

- perfil `strict`, controle `recommended`, autonomia `commit` (faz commit e
  pergunta antes de cada push);
- os packs `security`, `data` e `delivery`;
- `paid-eval`, `deploy` e `destructive-migration` em `control.ask_on`;
- um workflow de CI com o portão rápido em todo push e o lento (e2e, audit,
  build, smoke) em todo PR;
- áreas críticas: `auth`, `billing`, `permissions`.

### Uma fatia em área crítica

`/spekko:shape times podem compartilhar um projeto com outro time` gera uma
fatia que toca `permissions`, então o pack de segurança adiciona uma seção
"Threats". Cada abuso vira critério de aceite:

```markdown
## Threats
- A member of team B guesses the ID of a project of team A → PROJ-AC7
- A viewer tries to change a shared project → PROJ-AC8

## Spec delta
### ADDED
- PROJ-R5 (specs/projects.md): a project can be shared with another team, read-only or read-write
- PROJ-AC7 (PROJ-R5): Given a project not shared with team B, when a member of B requests it, then the answer is not found
- PROJ-AC8 (PROJ-R5): Given a read-only share, when a member of B edits a task, then the answer is forbidden
### MODIFIED
- PROJ-R2 (specs/projects.md): a project's members now include the teams it is shared with

## Constitution check
- "Every query is scoped by tenant": kept, sharing adds an explicit join table, never a bypass.
```

O pack de dados torna a migração parte da fatia: uma tabela nova
`project_shares`, com a migração criada pela mesma tarefa, e a checagem de
migrações no portão rápido. Renomear uma coluna com dados vivos usaria expand
e contract, em duas fatias.

No build, os testes vêm primeiro na área crítica: o `qa` escreve os testes de
PROJ-AC7 e PROJ-AC8, que falham, antes de o implementer escrever o código. No
Prove, o portão lento roda e2e, `npm audit` e um scan de segredos, o build de
release e um smoke test do container. No Close, o `/spekko:sweep` checa as
áreas críticas, e o agente pergunta antes do push.

O deploy fica com o CI/CD e com as pessoas: o Spekko nunca faz deploy em
produção.

---

## Greenfield: uma ferramenta de linha de comando

Uma ferramenta pequena em Go que renomeia fotos pela data em que foram tiradas.
O preset `personal` serve para um projeto de fim de semana, e o `product` para uma
ferramenta que outras pessoas vão instalar. Nos dois casos, a demo é uma sessão
de terminal:

```yaml
demo:
  kind: cli
```

```
Guia de demo, S2 Dry run
1. go run . --dry-run ./testdata/photos
   → 2023-07-14_1032.jpg ← IMG_0042.jpg   (12 arquivos, nada alterado)
2. go run . ./testdata/photos
   → 12 arquivos renomeados
```

Com o perfil `lite` não há revisão de spec nem checagem de arquitetura
separadas, e o arquivo da fatia fica em uma página.

---

## Brownfield: uma API REST legada

Uma API Express de seis anos, com 40 endpoints, poucos testes e nenhuma regra
documentada. Objetivo: mudar com segurança a partir de agora, sem documentar
tudo antes.

### 1. Setup e mapa

```
/spekko:init
/spekko:map
```

O `init` detecta uma base de código existente, lê os scripts de teste e lint
do `package.json`, e leva as regras que já estão em `CLAUDE.md` ou
`CONTRIBUTING.md` para a constituição, com sua concordância.

O `map` roda um mapper por área, verifica cada comando rodando-o, e escreve
`spekko/context.md`: a stack, a estrutura, os comandos que funcionam e quanto
demoram, as convenções e os pontos frágeis. Também lista as capabilities em
`spekko/product.md`, com status `as-is`. Nenhuma spec detalhada ainda:

```markdown
| Prefix | Capability | Spec | Status |
|---|---|---|---|
| ORD | Orders | — | as-is |
| PAY | Payments | — | as-is |
| CUST | Customers | — | as-is |
```

### 2. A primeira mudança é uma fatia

```
/spekko:shape clientes podem cancelar um pedido em até 24 horas
```

Pedidos não têm spec, então o shape primeiro escreve uma spec *as-is* curta,
só do comportamento que a mudança toca. Cada regra é lida do código e marcada
`[AS-IS]` até você confirmar que é intencional:

```markdown
- ORD-R1 [AS-IS]: An order moves from "pending" to "paid" when the payment is confirmed.
- ORD-R2 [AS-IS]: A paid order cannot be edited.
```

Pagamentos são área crítica, então, antes de qualquer mudança, o `qa` escreve
testes de caracterização que fixam o comportamento atual. Um teste que quebrar
depois mostra um comportamento que mudou sem querer.

A fatia então adiciona a regra nova (`ORD-R3`: cancelar em até 24 horas, com
reembolso pelo provedor de pagamento) e seus critérios, e passa por build,
prova e close como qualquer outra. O resto do sistema continua sem spec até
uma fatia tocar nele.

### 3. Correções pequenas

```
/spekko:quick a busca de /customers ignora acentos
```

O caminho rápido procura o comportamento nas specs. Se nenhuma regra cobre o
bug, ele adiciona a regra que o bug revela. Escreve um teste que falha, corrige
o código, faz commit em `fix/customer-search-accents` e abre o PR.

---

## Brownfield: uma funcionalidade com LLM num app existente

Um app de suporte já usa o Spekko com o preset `product`. A próxima
funcionalidade sugere respostas a tickets de clientes com um LLM. Os tickets
têm dados pessoais.

### Ligar o pack ai

Edite `spekko/config.yaml` (ou rode `/spekko:init upgrade` antes, para incluir
as chaves que o projeto ainda não tem):

```yaml
packs:
  - ai
control:
  ask_on:
    - paid-eval
    - tracked-artifact
commands:
  eval:
    - run: "python -m evals.suggest --set data/tickets-eval/"
      paid: true
protected_paths:
  - data/tickets-raw/
  - data/tickets-eval/
evals:
  report: evals/out/report.json
  show_examples: false        # exemplos exporiam dados de clientes
tracked:
  datasets:
    - id: tickets-eval-2026q4
      path: data/tickets-eval/
      version: "sha256:..."
  prompts:
    - id: suggest-reply
      path: prompts/suggest_reply.md
      version: "sha256:..."
```

O agente nunca lê os tickets protegidos. Quem lê é o comando de avaliação, e o
hook de guarda permite esse comando só porque ele é exatamente igual a uma
entrada de `commands.eval`. Um comando que só calcula hash também pode citar um
caminho protegido, porque nunca mostra o conteúdo.

### A fatia

```markdown
- SUPP-AC5 (SUPP-R4): metric acceptance_rate >= 0.6 on eval "tickets-eval-2026q4"
- SUPP-AC6 (SUPP-R5): metric pii_leak_rate == 0 on eval "tickets-eval-2026q4"
- SUPP-AC7 (SUPP-R6): metric p95_latency_ms <= 2500 on eval "tickets-eval-2026q4"
```

O arquivo de prompt é rastreado, então mudá-lo é mudança de comportamento. Ele
entra em "Tracked artifacts" no delta da spec, é revisado como código (por
exemplo, por texto não confiável do ticket injetado no prompt), e
`tracked-artifact` em `ask_on` faz o agente perguntar antes de mudá-lo. No
Close, os hashes são recalculados. Um arquivo rastreado que mudou sem estar
listado é apontado como *drift*.

No Prove, a demo do modelo mostra cada métrica antes (o último valor
registrado na branch principal) e depois. Com `show_examples: false`, ela não
mostra exemplos, só as métricas.

---

## Brownfield: um projeto com uma spec grande

Um projeto que já tem uma spec longa, um plano e uma lista de tarefas pode
migrar aos poucos. Mantenha os arquivos, rode `/spekko:init` e depois
`/spekko:spec split <arquivo>` para levar as regras a uma spec por capability,
com o mapeamento dos IDs antigos para os novos. Os passos estão em
[Vindo de uma spec monolítica](README.md#vindo-de-uma-spec-monolítica).

---

## Quanto conduzir

| Situação | Rode |
|---|---|
| Uma fatia arriscada, e você quer ver cada escolha | `/spekko:shape --guided` |
| Uma fatia de rotina que você confia ao agente | `/spekko:shape --auto` |
| Uma milestone com regras claras, revisada no fim | `/spekko:shape --pilot` |
| Uma pausa entre as lanes do build | `/spekko:build --guided` |
| Sempre perguntar antes de avaliação paga, em qualquer nível | adicione `paid-eval` em `control.ask_on` |
| Commit pelo agente, push por você | `git.autonomy: commit` |
| Só para você, não para o time | as mesmas chaves em `spekko/config.local.yaml` |

Mais combinações por tipo de projeto em
[Customization](../customization.md).
