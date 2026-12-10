# <img src="../../assets/logo-title.png" alt="" width="32" align="top"> Spekko: guia em português

> **Começando agora?** Veja os [exemplos](exemplos.md): um quick start e
> projetos greenfield e brownfield de vários tipos, do estudo ao comercial.

Spekko é um framework de desenvolvimento orientado a especificação
(*spec-driven*) para o Claude Code, sem cascata. A especificação é a fonte da
verdade, mas nunca fica "pronta" antes do código: ela cresce uma fatia vertical
por vez, e cada fatia devolve para a spec o que aprendeu.

Serve para projetos novos (*greenfield*) e para bases de código existentes
(*brownfield*), e se adapta a cada projeto em três eixos: quanto processo,
quanta autonomia da IA e quanta autonomia no Git.

> Este guia resume a documentação em inglês. As referências completas estão em
> [`docs/methodology.md`](../methodology.md), [`reference/`](../../reference/) e
> no [README](../../README.md).

## Princípios

1. **A spec é o contrato, não uma fase.** O comportamento é escrito antes de ser
   construído, mas só o que a próxima fatia precisa.
2. **Toda fatia termina em software funcionando**, demonstrado no sistema
   rodando, atravessando todas as camadas necessárias.
3. **Confiabilidade vem de portões automáticos, não de aprovações.** Testes,
   type check, hook de guarda, review automático e CI seguram os defeitos; a
   pessoa decide só o que exige julgamento.
4. **Dois portões humanos por fatia, por padrão**: aprovar o *shape* e aceitar
   a *demo*. O nível de controle aumenta ou reduz isso.
5. **Decidir, registrar, seguir.** Ambiguidade que não fere a constituição é
   resolvida pela leitura mais simples, registrada como `[ASSUMED]` e mostrada
   na demo.
6. **Especifique o que você toca.** No brownfield, a spec de uma área é escrita
   quando uma fatia vai mexer nela. Não existe fase de "documentar tudo".
7. **Escreva uma vez.** Cada regra mora em um lugar só; os testes citam o ID e
   a rastreabilidade é derivada, nunca mantida à mão.
8. **Pequeno e curto.** Fatias pequenas, branches que vivem dias, e ajuste que
   cresce vira a próxima fatia.

## O ciclo

```
          Shape ──G1──▶ Build ──▶ Prove ──G2──▶ Close
            ▲                                     │
            └──────── aprendizados, spec, roadmap ◀┘
```

| Etapa | O que acontece | Skill |
|---|---|---|
| Shape | objetivo, demo, delta de spec, riscos e lista curta de tarefas por *lane* | `/spekko:shape` |
| **G1** | você aprova o shape (uns 5 minutos de leitura) | |
| Build | lanes em paralelo, testes antes em áreas críticas, portão automático e commit por tarefa, um review automático | `/spekko:build` |
| Prove | o próprio agente roda a demo e entrega um guia de teste | `/spekko:build` |
| **G2** | você aceita a demo ou manda notas (no máximo 2 rodadas) | `/spekko:adjust` |
| Close | rastreabilidade, specs reconciliadas, decisões registradas, roadmap atualizado, pull request | `/spekko:close` |

### Por que não é cascata

Cascata roda cada fase sobre o produto inteiro (todos os requisitos, depois todo
o desenho, depois todo o código) e o feedback chega no fim. No Spekko, toda
atividade acontece dentro de cada fatia, sobre uma parte pequena do produto. O
planejamento usa três horizontes:

| Horizonte | Detalhe | Onde |
|---|---|---|
| Agora | a fatia atual: delta de spec, tarefas, demo | `spekko/slices/<id>.md` |
| Próximo | uma ou duas fatias: objetivo e demo em uma linha | `spekko/roadmap.md` |
| Depois | lista de ideias, uma linha cada | `spekko/roadmap.md` |

Acima dos horizontes ficam as **milestones** (opcionais): cada uma agrupa as
fatias que levam a um objetivo, com um critério de saída que uma pessoa
consegue conferir de ponta a ponta ("todo card salvo mostra uma arte feita
para ele"). Só uma fica ativa por vez: as fatias dela ocupam o Agora e o
Próximo, e as milestones seguintes ficam numa linha. A milestone ativa tem um
**percurso**: a lista ordenada e provisória das fatias que levam ao critério
de saída, uma linha cada (o que a pessoa consegue fazer ao fim da fatia e o
comando que a planeja). É a linha-guia do que pedir em seguida: o Próximo são
os 1 ou 2 primeiros itens abertos dele, o `/spekko:shape` sem ideia pega o
primeiro, e cada close revisa o resto com o que foi aprendido. O percurso não
tem tarefas: elas nascem no shape, uma fatia por vez. O `/spekko:status`
mostra o percurso e o progresso (por exemplo, 2 de 4 fatias). Quando fecha a fatia que
cumpre o critério, o close acrescenta uma demo da milestone inteira e uma
retrospectiva curta, e sugere uma tag de release. É um objetivo com saída,
não uma árvore de épicos e histórias.

```markdown
## Milestones
- M1 First card — done (2026-11-29) — exit: a person creates and saves a card
- M2 Cards with art — active — exit: every saved card shows art made for it
  Route (provisional; tasks come from /spekko:shape):
  - [x] S4 Library and versions — a person sees each version of a card
  - [ ] S5 Art prompt — a person gets art made from a card's text — building
  - [ ] S6 Art storage — the art survives a restart — `/spekko:shape art storage`
  - [ ] S7 Art for older cards — cards saved before M2 show art too — `/spekko:shape art for older cards`
## Now
- S5 Art prompt (M2) — building
## Next
- S6 Art storage (M2) — demo: the art survives a restart
- S7 Art for older cards (M2) — demo: a card saved before M2 shows art
```

Decisões de arquitetura caras de mudar (modelo de dados, formatos gravados,
contratos públicos) são tomadas na primeira fatia que as exercita e registradas
em `spekko/decisions.md`. O resto é decidido quando for preciso.

### Rápido sem perder confiabilidade

| Gargalo comum em spec-driven pesado | Resposta do Spekko |
|---|---|
| Aprovar cada commit e cada push | Commit e push automáticos na branch da fatia; a main é bloqueada pelo hook; você revisa a fatia inteira |
| Spec, plano e lista de tarefas gigantes | Uma spec por capability com limite de tamanho; tarefas dentro do arquivo da fatia; o agente lê só o que a fatia cita |
| A mesma regra repetida em spec, plano, tarefas e tabela de cobertura | A regra mora num lugar; os testes citam o ID; `/spekko:trace` deriva a cobertura |
| Tarefas detalhadas com meses de antecedência | Só a fatia atual é detalhada |
| Tudo em série | Lanes por área em paralelo quando os arquivos não se sobrepõem |
| O agente para a cada dúvida | Decide, registra e segue; as dúvidas aparecem na demo |
| Ciclos de ajuste sem fim | No máximo duas rodadas; o resto vira próxima fatia |
| Review só por leitura humana | Review automático por risco: área crítica tem teste antes e review próprio |
| Fatias que só crescem | Orçamento de linhas revisáveis (`limits.slice_max_changed_lines`; lockfiles, snapshots e código gerado não contam). Fatia que não dá para diminuir sem perder a demo declara o próprio orçamento no G1; passou do orçamento, o build pergunta antes de mover as lanes restantes para a próxima fatia |
| Muitas fatias soltas, sem noção de progresso | Milestones opcionais agrupam fatias em torno de um objetivo com critério de saída, e o percurso da milestone ativa diz a ordem das próximas; o `/spekko:status` mostra o andamento |
| Referência quebrada achada por gente | `spekko-lint` acha ID duplicado, inexistente ou removido em segundos, no Close e no CI |

## Versão simplificada ou completa

A primeira pergunta do `/spekko:init` é a versão
([`experience.md`](../../reference/experience.md)). É uma escolha pessoal,
salva em `spekko/config.local.yaml`, e dá para trocar a qualquer momento.

| Versão | O que faz | Escolha quando |
|---|---|---|
| `complete` (padrão) | explica e pergunta todas as opções no setup, e mostra todo o detalhe no trabalho: código, nomes de arquivo, IDs, Git, saída dos testes | você quer acompanhar e conduzir cada parte |
| `simplified` | setup de uma ou duas perguntas, e uma conversa sobre o que o produto faz, não sobre como o código faz: palavras do dia a dia, sem código, todo comando pronto para copiar e, quando a vez é sua, o que clicar ou digitar | você quer focar no resultado, ou projetos de software são novidade para você |

A versão simplificada é personalizável. Dá para manter partes da completa:

| Item | Mantém |
|---|---|
| `git` | branches, commits e pull requests pelo nome, cada um explicado na primeira vez |
| `code` | código, nomes de arquivo e diffs nas respostas |
| `advanced` | no setup, as perguntas de preset, áreas críticas, packs, CI e controle; no trabalho, os comandos avançados quando fizerem sentido |

Na simplificada sem `advanced`, o setup usa o preset recomendado, os packs e
as áreas críticas detectados e os padrões, e lista tudo no resumo. A única
exceção: se o projeto parece comercial (usuários reais, dados), ele pergunta o
preset.

O método é o mesmo nas duas versões: plano curto que você aprova, testes que
conferem o resultado, uma demo para você experimentar e um histórico no Git
para voltar atrás. Por isso, mesmo a simplificada é muito melhor do que pedir
código à IA e torcer.

## Setup claro e modo tutorial

O `/spekko:init` foi feito para quem nunca usou o Spekko:

- abre com uma orientação curta: o que o setup vai escrever, que cada
  pergunta tem uma resposta recomendada, e que tudo pode ser mudado depois;
- **explica cada opção antes de perguntar**: o que muda no dia a dia e
  quando escolher. A recomendação vem primeiro, com o motivo tirado do que
  ele detectou ("recomendado: product, porque o repositório tem testes e CI
  mas nenhum arquivo de deploy");
- antes do preset, mostra uma tabela comparando `personal`, `product` e
  `commercial`. A opção **custom** pergunta perfil, controle e autonomia do
  Git um por um, cada um com sua própria tabela;
- os textos vêm das tabelas "Choosing" de [`presets.md`](../../reference/presets.md),
  [`profiles.md`](../../reference/profiles.md),
  [`control.md`](../../reference/control.md) e
  [`git.md`](../../reference/git.md).

**Modo tutorial (opcional).** O init pergunta se você quer o tutorial. Com
`tutorial: true` em `spekko/config.local.yaml`, toda skill:

1. começa mostrando onde você está no ciclo (`Shape ▸ G1 · Build · Prove · G2 · Close`)
   e o que vai fazer agora;
2. explica cada termo (ID, lane, portão, `[ASSUMED]`…) na primeira vez que ele
   aparece;
3. em cada pergunta, diz por que está perguntando e aonde cada resposta leva;
4. termina com um bloco "Tutorial": o que aconteceu, quais arquivos abrir, o
   próximo comando e uma dica.

O tutorial só acrescenta explicações: não muda o que as skills fazem e não
escreve nada no repositório. É pessoal (cada pessoa liga para si). Quando a
sua primeira fatia fecha, o Spekko oferece desligar. Detalhes em
[`reference/tutorial.md`](../../reference/tutorial.md).

## Pode chamar de Spekko

Num projeto com Spekko, o agente principal da sessão se chama **Spekko**
(está no bloco do `CLAUDE.md`). Dá para falar com ele pelo nome: "Spekko, o
que vem agora?". Quando o pedido corresponde a um comando, ele roda o comando
ou diz qual é. Os subagentes mantêm o nome do papel (`spekko:qa`,
`spekko:reviewer`…). Projetos que já usam o Spekko ganham isso pedindo ao
`/spekko:init` para reescrever o bloco do `CLAUDE.md`.

## Os três ajustes

Em `spekko/config.yaml`. São independentes, e qualquer combinação funciona.

| Opção | Em palavras simples | Escolha quando |
|---|---|---|
| `lite` | o mínimo de processo: autorrevisão, sem revisão de spec nem de arquitetura | protótipo, estudo, spike |
| `standard` | checagens onde há risco: testes antes e revisão própria em áreas críticas, uma revisão por fatia | a maioria dos produtos |
| `strict` | todas as proteções: revisão de spec sempre, regra sem teste bloqueia o close, sweep sempre, CI antes do merge | pagamentos, saúde, sistemas regulados ou sensíveis |
| `guided` | você vê e decide cada escolha, e a IA pausa entre as lanes | primeiras fatias, aprender, mudança arriscada |
| `recommended` | a IA decide o pequeno (marca `[ASSUMED]`) e para no G1 e no G2 | quase sempre (padrão) |
| `auto` | a IA roda shape, build e close de uma fatia de uma vez, e a demo chega no PR (ou na entrega local) | fatias de rotina |
| `pilot` | a IA segue fatia após fatia e só para em decisões de negócio; você revisa tudo de uma vez no fim da milestone | projetos pessoais, milestone com regras claras |
| `push` | a IA faz commit e push da branch da fatia; você só faz o merge | quase sempre (padrão) |
| `commit` | a IA faz commit e pergunta antes de cada push | push dispara CI pago ou deploy de preview |
| `ask` | a IA pergunta antes de cada commit e de cada push | aprendendo Git, repositório com regras rígidas |

| Ajuste | Decide | Valores |
|---|---|---|
| `profile` | quanto processo e verificação cada fatia tem | `lite`, `standard`, `strict` |
| `control.level` | quanto a IA decide sozinha | `guided`, `recommended`, `auto`, `pilot` |
| `git.autonomy` | o que a IA faz no Git sem perguntar | `push`, `commit`, `ask` |

### Nível de controle

| Situação | guided | recommended (padrão) | auto | pilot |
|---|---|---|---|---|
| Ambiguidade ou escolha de desenho | pergunta, com a recomendação primeiro | segue a recomendação e registra `[ASSUMED]` | segue a recomendação e registra `[ASSUMED]` | técnica: segue a recomendação (`[ASSUMED:technical]`); de negócio: pergunta |
| Portão G1 (shape) | espera; cada decisão cara vira pergunta | espera | mostra e segue | mostra e segue |
| Entre lanes do build | checkpoint: mostra e espera | não para | não para | não para |
| Portão G2 (demo) | espera | espera | não espera: fecha a fatia e abre o PR com o guia de demo | não espera, como no `auto` |
| Depois do close | para | para | para | segue para o próximo item do percurso, até cumprir o critério de saída da milestone |

- **Por execução:** qualquer skill aceita `--guided`, `--recommended`, `--auto`
  ou `--pilot` (por exemplo `/spekko:build --guided` ou `/spekko:shape --auto`).
- **Pessoal:** `control.level` em `spekko/config.local.yaml`, que não vai para o
  repositório.
- **Sempre perguntar certos tipos de decisão:** `control.ask_on` (por exemplo
  `new-dependency`, `spec-rule-change`, `expensive-decision`, `critical-area`,
  `ui-direction`, `scope-split`).
- **Sempre param, em qualquer nível:** regra da constituição em jogo,
  `[DECIDE]` bloqueante, ação irreversível e portão que continua falhando
  depois das tentativas. O merge na main é sempre seu, exceto o merge local
  do piloto (abaixo).

### Piloto automático

No nível `pilot`, um único `/spekko:shape` leva a fatia até o close e segue
para a próxima do percurso, até a milestone cumprir o critério de saída. O
Spekko só para, numa rodada de até quatro perguntas, em pontos de negócio:

- uma regra que o `product.md` e as specs não resolvem: o que o sistema faz,
  para quem, em que ordem, com que limite ("a lista ordena acentos como?");
- mudança de escopo: tirar algo da milestone, criar uma fatia fora do
  percurso, um critério de saída que não dá para cumprir;
- as paradas obrigatórias (constituição, `[DECIDE]` de negócio, ação
  irreversível, portão que continua falhando) e os tipos de `control.ask_on`,
  como dependência nova.

Escolhas técnicas (biblioteca já aprovada, estrutura de pastas, nomes,
esquema interno, ambiente, ordem das tarefas) viram `[ASSUMED:technical]` e
o trabalho segue. Por isso as perguntas abertas são marcadas com o tipo:
`[DECIDE:business]` ou `[DECIDE:technical]`. A demo não espera: o guia e as
suposições vão para o relatório do close, e suas notas chegam depois pelo
`/spekko:adjust`. No fim da milestone, ou numa parada, vem um relatório
único: fatias fechadas, demo da milestone, suposições numa tabela "mantém ou
muda" e perguntas abertas.

**Merge.** Com `git.merge: agent-local` num projeto sem remote, o próprio
close faz `git merge --no-ff --no-edit` da fatia na main depois que os
portões passam, e o guard libera exatamente esse comando. Com remote, o merge
continua seu: o piloto para no PR e retoma com `/spekko:shape --pilot`.

**Permissões.** O `/spekko:init` libera no `.claude/settings.json` os
comandos do ciclo (os do config e o preparo do ambiente, que instala só o
arquivo de dependências do projeto). Um `pip install` de pacote novo
continua sendo uma pergunta. Para o piloto também criar arquivos sem pedir
confirmação, ligue você mesmo o modo de edição automática do Claude Code: o
Spekko nunca muda o modo de permissão. Projetos em Python gravam os comandos
com o caminho do ambiente (`.venv/Scripts/python -m pytest -q`) no
`config.local.yaml`, para funcionarem sem ativar nada.

### Perfis

| Aspecto | lite | standard | strict |
|---|---|---|---|
| Specs por capability | opcionais | obrigatórias | obrigatórias, toda regra com critério de aceite |
| Testes antes (`qa`) | nunca | áreas críticas | áreas críticas e caracterização antes de mexer em legado |
| Review | autorrevisão | um por fatia e por tarefa em área crítica | igual ao standard, no modelo mais forte |
| Rastreabilidade no fechamento | não | informa | bloqueia se faltar teste |
| Varredura de segurança | não | se tocou área crítica | sempre |

## Packs

O núcleo é igual para todo projeto. O que só alguns projetos precisam vem em
*packs*, listados em `packs:` no config. Um pack só acrescenta passos e
verificações quando está ligado, então quem não usa não carrega peso nenhum.

### Pack `ai`

Para machine learning, aplicações com LLM, RAG e agentes. Comportamento de
modelo é medido, não afirmado.

- **Critério de aceite do tipo métrica.** Além do Given/When/Then:
  `IRRIG-AC4 (IRRIG-R2): metric recall >= 0.85 on eval "harvest-2025-val"`.
  A gramática é `metric <nome> <op> <limiar> on eval "<id do dataset>"`, e o
  dataset precisa estar declarado em `tracked.datasets`. Uma avaliação que
  cita o ID conta como cobertura no `trace`.
- **Portão lento de avaliação.** `commands.eval` roda no Prove e no Close,
  nunca a cada commit. Cada entrada diz se é paga (`paid: true`); avaliação
  paga é perguntada antes quando `paid-eval` está em `control.ask_on`. Os
  resultados ficam em "Eval results" no arquivo da fatia. Métrica abaixo do
  limiar é portão falhando: até `limits.eval_rounds` tentativas, depois
  parada obrigatória. Baixar limiar ou trocar o conjunto de avaliação é
  mudança de spec, aprovada por você.
- **`demo.kind: model`.** O Prove mostra a tabela antes/depois de cada
  métrica contra o limiar, e exemplos de acerto e de erro tirados do relatório
  da avaliação (`evals.report`), nunca do dataset.
- **Datasets e prompts rastreáveis.** `tracked.datasets` e `tracked.prompts`
  declaram `id`, `path` e `version`. Mudar um deles é mudar comportamento:
  aparece no delta da fatia, o review lê o diff do prompt como código, e o
  Close recalcula os hashes e acusa mudança não declarada.
- **Dados sensíveis.** Datasets brutos podem ficar em `protected_paths`: o
  agente roda o comando de avaliação, que lê os dados, mas nunca os lê. O hook
  permite só um comando de hash isolado e o comando de avaliação exatamente
  como está no config.

Detalhes: [`reference/packs/ai.md`](../../reference/packs/ai.md).

### Packs `security`, `data` e `delivery`

| Pack | Para | O que acrescenta |
|---|---|---|
| `security` | usuários, contas, pagamentos, dados pessoais | seção "Threats" na fatia que toca área crítica, com cada abuso virando critério de aceite; `commands.audit` (dependências e segredos) no portão lento; checklist de review (autorização, injeção, XSS/CSRF, SSRF, segredos em log); `sweep` sempre que uma área crítica muda |
| `data` | banco de dados | migração junto com cada mudança de modelo; migração aplicada nunca é editada; expand/contract para renomear ou remover com dados vivos; `commands.migrations` no portão rápido; teste de upgrade a partir da última release |
| `delivery` | serviços e containers | imagem com base fixada, usuário não root e healthcheck; CI com portão rápido em todo push e lento em todo PR; `commands.build` e `commands.smoke` no portão lento; nota de rollback; o agente nunca faz deploy em produção |

Detalhes em [`reference/packs/`](../../reference/packs/).

## Presets: do projeto pessoal ao comercial

O mesmo método serve para um experimento de fim de semana e para um produto
com usuários. O `/spekko:init` propõe um preset como ponto de partida, e tudo
pode ser ajustado depois:

| Preset | Para | Combinação |
|---|---|---|
| `personal` | projetos pessoais, estudo, ferramentas pequenas | lite + recommended, poucos arquivos, sem CI, e `prove.explain: true`: o guia de demo ganha uma seção "How it works" explicando como a fatia funciona. Combina com a versão simplificada. O init oferece o piloto automático (`pilot`) |
| `product` | produto em desenvolvimento | standard + recommended, CI oferecido |
| `commercial` | software profissional com usuários, dados e deploy | strict + recommended, autonomia `commit`, packs `security`, `data` e `delivery`, CI escrito |

Os packs detectados no projeto (por exemplo o `ai`) entram em qualquer preset.

## Instalação

```
claude plugin marketplace add ytosati/Spekko
claude plugin install spekko@spekko
```

Depois, no projeto: `/spekko:init`. Ele liga o plugin para o projeto no
`.claude/settings.json`, com atualização automática. Cada pessoa que trabalha
no projeto instala o plugin uma vez, com os dois comandos acima.

**Atualizar.** O Claude Code instala um Spekko novo quando a versão em
`.claude-plugin/plugin.json` muda. Projetos configurados pelo `/spekko:init`
ligam a atualização automática do marketplace: a sessão procura uma versão
nova depois da primeira mensagem. À mão, num terminal:

```
claude plugin marketplace update spekko
claude plugin update spekko@spekko
```

ou, numa sessão, `/plugin` → Marketplaces → spekko → Update marketplace.
Rode `/reload-plugins` (ou abra uma sessão nova) para carregar, e depois
`/spekko:init upgrade` em cada projeto: ele lista o que mudou desde a versão
gravada em `spekko_version` no config, atualiza a cópia do `spekko-lint.sh`,
acrescenta as chaves novas do config e grava a versão nova.

**GitHub é opcional.** Sem um remote, o Spekko trabalha localmente: faz os
commits, pula push e pull request e, quando uma fatia fecha, te dá os dois
comandos que guardam a versão na branch principal, prontos para copiar:

```
git switch main
git merge --no-ff slice/s4-nome
```

O `/spekko:init` cria o repositório se ele não existir e pede nome e e-mail
para os commits, se ainda não estiverem configurados. O Spekko avisa que o
trabalho só existe neste computador e explica como conectar um remote depois
(`git remote add origin <url>` e `git push -u origin main`); a partir daí, ele
passa a usar pull requests.

Um passo a passo completo, com o que aparece em cada comando, está nos
[exemplos](exemplos.md#quick-start-um-encurtador-de-links).

## Projeto novo (greenfield)

1. `/spekko:init`: propõe um preset e os packs detectados, explicando cada
   opção em palavras simples antes de perguntar, pergunta o que não conseguiu
   detectar e se você quer o tutorial, depois cria `spekko/`, o bloco no
   `CLAUDE.md`, as permissões e, conforme o preset, o CI, e faz commit em
   `chore/setup-spekko`. Numa pasta vazia, ele antes cria o repositório com
   um primeiro commit vazio, para a branch principal existir.
2. Faça o merge do PR de setup (sem GitHub, rode os dois comandos que ele
   te dá). O `git status` deve ficar limpo: o `/spekko:shape` só começa
   assim.
3. `/spekko:shape`: a primeira fatia é o *walking skeleton*, o caminho de ponta
   a ponta mais fino possível pela stack real, com testes e CI rodando.
   Aprove (G1).
4. `/spekko:build`: constrói, faz commit e push por tarefa, revisa, sobe o
   sistema, roda a demo e entrega o guia.
5. G2: aceite ou mande notas com `/spekko:adjust <notas>`.
6. `/spekko:close`: reconcilia specs, atualiza o roadmap, abre o PR e propõe a
   próxima fatia.

## Projeto existente (brownfield)

1. `/spekko:init`: detecta stack, comandos e pastas, e leva as regras que o
   projeto já tem para a constituição (com sua concordância).
2. `/spekko:map`: escreve `spekko/context.md` (o sistema como ele é, com os
   comandos verificados e os pontos frágeis) e lista as capabilities. Nenhuma
   spec detalhada ainda.
3. `/spekko:shape <a mudança>`: antes do shape, o agente escreve uma spec
   *as-is* só da área tocada (regras marcadas `[AS-IS]`). Em área crítica,
   testes de caracterização fixam o comportamento atual antes da mudança.
4. Siga com build, adjust e close.

Correções pequenas não precisam de fatia: `/spekko:quick <a correção>` confere
a spec, cria um teste que falha, corrige, faz commit numa branch própria e abre
o PR.

### Vindo de uma spec monolítica

1. `/spekko:init` mantendo os arquivos atuais.
2. `/spekko:spec split <arquivo>`: as regras vão para uma spec por capability,
   com uma tabela de IDs antigos → novos em `spekko/decisions.md`.
3. As tarefas abertas viram roadmap: cada milestone ou fase vira uma
   milestone do roadmap, a atual ativa com as tarefas abertas como fatias em
   "Next", e o resto uma linha cada.

## Skills

| Skill | Uso |
|---|---|
| `/spekko:init` | configura o Spekko no projeto |
| `/spekko:map` | mapeia a base existente, ou escreve a spec as-is de uma área |
| `/spekko:shape` | desenha a próxima fatia e para no G1 |
| `/spekko:build` | constrói, revisa e prova a fatia, e para no G2 |
| `/spekko:adjust` | aplica as notas da demo em lote |
| `/spekko:close` | fecha a fatia, registra o aprendizado e abre o PR |
| `/spekko:quick` | via rápida para correções pequenas fora de fatias |
| `/spekko:spec` | escreve, muda ou divide specs fora do ciclo |
| `/spekko:status` | onde estamos, o progresso da milestone e qual é a próxima ação |
| `/spekko:trace` | cobertura regra → teste → código, derivada do código |
| `/spekko:explain` | explica um diff, uma tarefa ou uma fatia |
| `/spekko:sweep` | varredura de segredos e de áreas críticas |
| `/spekko:commit` | commit manual seguindo os padrões |

## Agentes

| Agente | Papel |
|---|---|
| `implementer` | constrói as tarefas de uma lane, código e testes juntos |
| `qa` | testes a partir da spec antes do código, e testes de caracterização |
| `reviewer` | review por risco de uma tarefa ou fatia; aponta, não corrige |
| `spec-reviewer` | ambiguidade, contradição e regra não testável no delta de spec |
| `architect` | decisões caras da fatia, com alternativas |
| `mapper` | lê o código existente e descreve como ele funciona hoje |
| `docs-writer` | documentação de usuário e de contribuidor, cada afirmação verificada |

O `/spekko:init` também pode gerar um agente por área (por exemplo
`backend-dev` e `frontend-dev`) com as convenções da stack do projeto.

## O que o Spekko cria no projeto

```
spekko/
  config.yaml          perfil, controle, comandos, áreas, git, limites
  config.local.yaml    preferências pessoais (fora do repositório)
  constitution.md      regras inegociáveis e a stack
  product.md           objetivo, escopo e capabilities
  context.md           o sistema existente (brownfield)
  roadmap.md           Milestones / Now / Next / Later / Done
  decisions.md         por que proteções e convenções existem
  standards/           padrões de código e de git
  specs/               uma spec por capability
  slices/              um arquivo por fatia
```

Em `areas:` do `config.yaml`, cada área tem um nome, as pastas que ela cuida
e o agente que mexe nelas. Áreas com pastas que não se sobrepõem são
construídas em paralelo:

```yaml
areas:
  web:
    paths: [src/web/, public/]
    agent: web-dev               # um agente do projeto em .claude/agents/
  api:
    paths: [src/api/, db/migrations/]
    agent: spekko:implementer    # o agente genérico
```

O init também acrescenta `*.sh text eol=lf` ao `.gitattributes`, para o
`spekko-lint.sh` não quebrar no Windows.

## Títulos e marcadores ficam em inglês

Num projeto em português, o conteúdo dos arquivos de `spekko/` é escrito em
português, mas os títulos das seções (`## Milestones`, `## Now`, `## Tasks`,
`### ADDED`), os rótulos (`Status:`, `Milestone:`, `Covers:`), os status
(`active`, `done`) e os marcadores (`[DECIDE]`, `[ASSUMED]`) ficam em inglês,
exatamente como nos templates. É por esses nomes que as skills e o
`spekko-lint` acham as partes de cada arquivo:

```markdown
## Milestones
- M1 Primeira versão — active — exit: uma pessoa cadastra um produto e o vê na lista
```

## Identificadores

| Item | Formato | Exemplo |
|---|---|---|
| Regra | `<PREFIXO>-R<n>` | `AUTH-R3` |
| Critério de aceite | `<PREFIXO>-AC<n>` | `AUTH-AC7` |
| Fatia | `S<n>` | `S4` |
| Tarefa | `S<n>-T<m>` | `S4-T2` |
| Milestone (opcional) | `M<n>` | `M2` |

Os IDs são estáveis: item removido vira `Removed.` e o número nunca é reusado.
Os commits citam a tarefa no rodapé (`Refs: S4-T2`).

## O arquivo da fatia

- **Delta de spec em três grupos.** As specs são editadas na branch da fatia;
  o delta é o resumo para revisar, em ADDED, MODIFIED e REMOVED, com o arquivo
  de cada ID.
- **Checagem da constituição.** As regras inegociáveis que a fatia coloca em
  jogo e como ela as mantém. Exceção só com motivo e aprovação no G1,
  registrada em `spekko/decisions.md`.
- **Análise de consistência** no fim do Shape: toda tarefa cobre um ID, todo
  critério novo tem tarefa, e a estrutura passa no `spekko-lint`.
- **Milestone e orçamento.** O cabeçalho diz a milestone da fatia
  (`Milestone: M2`, ou `none`). Quando a fatia não dá para ser menor sem
  perder a demo (o walking skeleton, um scaffolding), o shape escreve
  `Budget: 1400 lines — <motivo>` e pergunta no G1. O tamanho conta só
  linhas revisáveis (`limits.size_exclude` tira lockfiles, snapshots e código
  gerado). O build mede depois de cada lane, nunca divide uma tarefa nem um
  arquivo e, passando do orçamento, pergunta antes de mover o resto.
- **Construído não é concluído.** O agente termina a fatia como `closed`
  (portões verdes, PR aberto). Ela só vira `done` quando você faz o merge, e
  o próximo `/spekko:shape` registra isso.

## spekko-lint

Um script determinístico (bash, git e awk), copiado para cada projeto em
`spekko/bin/spekko-lint.sh`, que roda no Close e no CI sem precisar do plugin
nem de rede. Ele aponta:

- ID definido duas vezes, ou com prefixo diferente do arquivo;
- prefixo usado por duas capabilities;
- citação, em qualquer arquivo, de ID que não existe (ID removido gera aviso);
- critério de métrica fora da gramática, ou com conjunto de avaliação não
  declarado;
- `[DECIDE]` aberto em fatia já aprovada;
- fatia que cita uma milestone que o roadmap não lista, ou roadmap com o
  título `## Milestones` traduzido;
- spec acima do limite de linhas (aviso).

Só são checados IDs em maiúsculas com prefixo declarado nas specs, então
tokens que não têm nada a ver com specs nunca são acusados. Para atualizar a
cópia de um projeto: `/spekko:init upgrade`.

## Referências

O Spekko aproveita ideias de outros métodos spec-driven e deixa de fora o que
traria cerimônia ou cascata de volta:

| Método | Aproveitado | Deixado de fora |
|---|---|---|
| OpenSpec | specs por capability como fonte da verdade; delta em ADDED/MODIFIED/REMOVED; foco em brownfield | requisitos identificados por título, sem ID estável |
| GitHub Spec Kit | constituição checada no planejamento com exceções justificadas; análise de consistência antes de construir; marcadores de esclarecimento | documentos separados de research, data model, contracts e quickstart por feature |
| BMad Method | profundidade proporcional ao risco; suposições marcadas para uma pessoa confirmar; construído ≠ concluído; orçamento de tamanho; retrospectiva | árvore de iniciativas, épicos e histórias, e o elenco de personas |
| GAAI | checagem estrutural determinística no CI; contexto carregado sob demanda | daemon de entrega paralela e memória em várias categorias |

## Segurança

O hook de guarda do plugin roda antes das ferramentas de shell e de arquivo,
nos projetos que usam Spekko. Ele bloqueia commit, merge e push na main, force
push, comandos destrutivos de Git e shell, e qualquer acesso aos caminhos
protegidos do config. Ele leva cerca de 0,1 s por chamada, sem processos
extras no caso comum.

## Licença

[MIT](../../LICENSE)
