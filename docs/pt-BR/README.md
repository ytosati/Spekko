# <img src="../../assets/logo-title.png" alt="" width="32" align="top"> Spekko: guia em português

**Spekko é um método para construir software com IA, em forma de plugin do
Claude Code.** Você pede com suas palavras. Mudanças pequenas são feitas na
hora; as que custam caro se derem errado ganham um plano curto, testes, uma
revisão profunda e uma demo.

[Começar](#começar) · [Exemplos](exemplos.md) · [O método](#o-método) ·
[Configuração](#configuração) · [English](../../README.md)

## Por que usar

Pedir código para uma IA é rápido, até que uma mudança quebra a anterior,
ninguém sabe o que foi decidido no caminho e há mais código do que alguém
consegue ler. Escrever especificações completas antes resolve parte disso, mas
deixa toda mudança lenta. No Spekko, quem decide o processo é o risco de cada
pedido:

- **Uma entrada só.** Diga o que você quer. O Spekko escolhe quanto processo é
  preciso e explica o motivo em uma linha.
- **O pequeno continua rápido.** Uma correção simples ganha um teste, a mudança
  e é salva. Sem plano, sem perguntas, sem revisor.
- **Você não lê tudo.** Um agente que não construiu a mudança lê ela inteira,
  código e decisões, inclusive as que ninguém registrou. Chegam até você no
  máximo três decisões para responder e três trechos que valem a leitura.
- **O que funcionava continua funcionando.** Os testes rodam antes de cada
  versão salva e, em código existente, o comportamento atual é fixado antes de
  mudar.
- **Sempre dá para voltar.** Cada entrega é um merge, e desfazer é um pedido.

## Começar

Você precisa do [Claude Code](https://code.claude.com) e do Git. Uma conta no
GitHub é opcional: sem ela, o Spekko guarda todas as versões no seu computador.

**1. Instale o plugin**, num terminal:

```
claude plugin marketplace add ytosati/Spekko
claude plugin install spekko@spekko
```

**2. Configure o projeto**, novo ou existente, numa sessão do Claude Code aberta
na pasta dele:

```
/spekko:init
```

O Spekko olha a pasta primeiro e faz no máximo três perguntas: num projeto novo,
o que ele é e para quem; o modo, `result` ou `code`; num projeto existente, o que
ele pode fazer sem perguntar, como instalar as dependências; e, no modo `code`, se
as áreas críticas que ele encontrou estão certas. O resto recebe um padrão, que
ele conta e você muda pedindo.

**3. Peça alguma coisa**

```
Spekko, deixe as pessoas recuperarem a senha
```

ou `/spekko:do deixe as pessoas recuperarem a senha`. Vem um plano de até 15
linhas. Responda no cartão que vem junto, ou com "ok", experimente quando ficar
pronto e diga "ficou bom" para guardar. As perguntas vêm em cartões para clicar,
quando o aplicativo tem esse recurso.

### No dia a dia

| Você quer | Diga ou rode |
|---|---|
| mudar qualquer coisa | o que você quer, ou `/spekko:do <o quê>` |
| continuar o que está aberto, ou a próxima entrega | `/spekko:do` |
| pular a parada no plano | "faz direto", ou `--direct` (não vale para mudança crítica) |
| ajustar o que acabou de ver | suas notas, todas juntas |
| desfazer | "volte como era antes disso" |
| saber como as coisas estão | "onde estamos?" ou `/spekko:status` |
| entender uma parte do código | "como funciona X?" ou `/spekko:map <parte>` |
| entender uma mudança | "explique esta branch" |
| procurar segredos vazados | "veja se tem algum segredo vazando" |
| trabalhar no outro modo | "mude para o modo code" |
| levar o projeto para uma versão nova do Spekko | `/spekko:init upgrade` |

## O método

Uma pergunta define o processo: **quanto custaria um erro aqui?**

```
             ┌─ pequeno ─────────▶ construção ────────────────────────▶ salvar
 pedido ─────┼─ médio ───▶ plano ─▶ construção ─▶ revisão ─▶ demo ─────▶ salvar
             └─ crítico ─▶ plano ─▶ regras e testes ─▶ construção ─▶ revisão ─▶ demo ─▶ salvar
                             │                                         │
                        você aprova                                você aceita
```

| Tamanho | Quando | O que acontece |
|---|---|---|
| **pequeno** (`small`) | fácil de desfazer, num lugar só, nada para combinar antes | teste, quando é correção ou comportamento, a mudança, a checagem, salvo |
| **médio** (`medium`) | comportamento novo, ou mudança em vários lugares | plano de até 15 linhas, construção, uma revisão, demo |
| **crítico** (`critical`) | acesso, dinheiro, dados pessoais, contratos que outros usam, ou o que não dá para desfazer | o mesmo, com as regras escritas e os testes antes do código |

Você pode subir o tamanho, ou baixar um médio para pequeno. Um crítico nunca
baixa.

Cada commit roda os testes do que mudou. A suíte completa passa antes de qualquer
coisa chegar à branch principal: no CI, quando ele a roda, ou no seu computador,
em segundo plano. Uma suíte lenta não deixa lenta uma mudança pequena.

### Os dois momentos que são seus

**O plano** diz o que a pessoa vai poder fazer, como vamos ver isso funcionando,
o que fica de fora e no máximo três perguntas. Ele fica na conversa e, depois de
aprovado, no primeiro commit da branch.

**A demo** chega depois que o próprio agente subiu o sistema e fez todos os
passos. Ela conta também como o trabalho foi feito: o tamanho, os agentes
chamados ou não, e o motivo. Você aceita ou manda notas, que são aplicadas de
uma vez.

Depois de cada entrega salva, o Spekko sugere `/clear`. Uma conversa limpa é mais
rápida e erra menos, e o trabalho não se perde: o estado está no projeto. Se você
disse na conversa como gosta de trabalhar, ele antes se oferece para guardar isso
no `CLAUDE.local.md`, que é só seu. Continue com `/spekko:do`.

Entre os dois, o agente só para no que nunca pode decidir sozinho: quebrar uma
regra da constituição, uma ação sem volta ou que sai do projeto, gastar
dinheiro, ou uma checagem que continua falhando.

### A revisão

Ler o código gerado, e achar as decisões escondidas nele, é a parte mais lenta
que sobrou para uma pessoa. A revisão existe para encurtar essa leitura. Um
agente que não construiu a mudança lê tudo uma vez:

- **as decisões**, inclusive as que ninguém registrou: o que é guardado, quem
  pode ver, o que acontece quando falha, o que foi entendido de um jeito quando
  havia dois;
- **o código**, contra o plano, as regras, a segurança, os dados e o que já
  funcionava;
- **a prova**: se cada teste importante falharia caso a regra quebrasse.

Problemas reais são corrigidos e conferidos antes de você ver qualquer coisa.
Chegam até você um veredito, **no máximo três decisões**, **no máximo três
trechos** para ler e o que não deu para verificar. Não há revisão a cada passo,
nem em mudança pequena.

### Projeto novo e projeto existente

| | Projeto novo (greenfield) | Projeto existente (brownfield) |
|---|---|---|
| **Começo** | conversa curta: o que é e para quem | mapa de uma página, com os comandos testados |
| **Primeiro passo** | a versão mais fina que já roda, com testes | testes que fixam o comportamento de hoje, só onde a mudança toca |
| **Regras escritas** | quando surge uma área crítica | para as regras críticas que a mudança toca |
| **Convenções** | o Spekko propõe | as do projeto prevalecem |

Num projeto existente, o setup também lista o que já falhava antes do Spekko: um
teste, uma dependência vulnerável. Cada correção entra na lista de entregas,
pequena quando pode ser, e a primeira entrega não é culpada por ela. O que falhar
depois não entra nessa lista sem o seu sim.

Não existe fase de "documentar tudo" nem de especificar o produto inteiro. A
lista de entregas em `spekko/product.md` tem uma linha para cada e é revista
depois de cada entrega.

### Comparado a pedir direto para a IA

| O que dá errado | O que o Spekko faz |
|---|---|
| Uma mudança quebra o que funcionava | testes antes de cada versão salva; em código existente, o comportamento de hoje é fixado antes |
| Ninguém sabe o que a IA decidiu | a revisão encontra as decisões e traz as que importam |
| Há código demais para ler | no máximo três trechos |
| Não dá para voltar | cada entrega é um merge, e desfazer é um pedido, testado antes numa cópia dos seus dados |
| A IA vai para outro lado | um plano de 15 linhas antes de tudo que não é pequeno |
| "Pronto", mas não roda | o agente faz a demo antes de você |
| Fica lento | um pedido pequeno pula tudo isso |

São as razões do desenho, não resultados medidos. Para saber quanto o método
vale no seu projeto, faça algumas tarefas parecidas com e sem ele e compare o
tempo, as suas interrupções e os defeitos que aparecem depois.

## Os dois modos

| | `result` | `code` |
|---|---|---|
| **Para** | quem quer o produto e não trabalha com o código | quem desenvolve e quer conduzir |
| **Plano** | o que a pessoa vai poder fazer | também arquivos, contratos, dados e dependências novas |
| **Decisões** | pela consequência: "quem tiver o link vai ver a lista" | com a alternativa, o custo de mudar depois e as linhas |
| **Git** | fora da vista: "ficou bom" salva, "volte" desfaz | branches, commits e pull requests |
| **Merge** | aceitar a demo faz o merge; mudança pequena é salva na hora | sempre seu |

As garantias são as mesmas nos dois. O modo é pessoal (fica em
`spekko/config.local.yaml`), então duas pessoas podem trabalhar no mesmo projeto,
cada uma no seu.

## Comandos e agentes

| Comando | Para que serve |
|---|---|
| `/spekko:do` | fazer, mudar, corrigir, ajustar, continuar ou desfazer |
| `/spekko:status` | ver como as coisas estão e o que vem depois |
| `/spekko:map` | entender código existente, inteiro ou uma parte |
| `/spekko:init` | configurar um projeto, ou atualizar com `upgrade` |

| Agente | Papel |
|---|---|
| `reviewer` | a revisão profunda: código e decisões, cada achado confirmado |
| `qa` | escreve os testes das regras críticas antes do código, e os que fixam o comportamento existente |
| `implementer` | constrói uma área quando várias são feitas ao mesmo tempo |
| `mapper` | lê código existente e conta como ele funciona hoje |

## O que o Spekko cria no projeto

```
spekko/
  config.yaml        modo, áreas críticas, comandos, caminhos protegidos
  constitution.md    a stack e as regras que toda mudança respeita
  product.md         objetivo, usuários e a lista de entregas
  context.md         projeto existente: mapa de uma página
  standards/code.md  padrões de código
  specs/             regras das áreas críticas, a partir da primeira
  decisions.md       escolhas caras de mudar, a partir da primeira
  bin/               spekko-lint.sh, a checagem das regras
```

Também cria um bloco curto no `CLAUDE.md` e permissões em `.claude/`. O estado
do trabalho fica no Git: uma branch aberta é trabalho em andamento, o primeiro
commit dela é o plano, e um merge é uma entrega.

## Configuração

`spekko/config.yaml` é do time. `spekko/config.local.yaml` é seu, não vai para o
Git e prevalece. O que mais importa:

| Chave | Para que serve |
|---|---|
| `mode` | `result` ou `code` |
| `critical_areas` | o que ganha regras escritas, testes antes do código e a revisão mais atenta |
| `protected_paths` | o que o agente nunca lê nem escreve; o hook de guarda garante |

O resto é detectado pelo `/spekko:init`. Todas as chaves estão em
[Customization](../customization.md) (em inglês).

**Packs** trazem o que só alguns projetos precisam, e o `init` liga os que
detecta:

| Pack | Acrescenta |
|---|---|
| `ai` | critérios que são métricas (`metric recall >= 0.85 on eval "val-2025"`), avaliação antes da demo, comparação de antes e depois |
| `security` | mau uso transformado em regra, auditoria de dependências e segredos, checklist de segurança na revisão |
| `data` | migração junto com cada mudança do modelo, teste de atualização |
| `delivery` | CI, teste do build e do artefato, um jeito de voltar atrás |

## Projeto que já tem um método próprio

Quando o projeto tem regras de trabalho, uma spec grande, listas de tarefas ou
skills próprias, o `/spekko:init` mostra o que encontrou e pergunta se o Spekko
assume o processo. Se sim, ele primeiro lê o que existe e conta o que entendeu:
o que o produto final deve ser, o que já funciona, o que falta e as regras que
nunca mudam. Você corrige antes de qualquer coisa ser escrita. Depois:

- as regras do produto vão para a constituição, palavra por palavra;
- a spec, os padrões de código e o registro de decisões existentes ficam onde
  estão e continuam valendo; o `spekko-lint` pode listar as regras dessa spec que
  nada testa;
- as tarefas abertas viram uma lista curta de entregas;
- você recebe a lista de skills, agentes e hooks que ficaram redundantes, e eles
  só são removidos se você disser.

## Vindo de uma versão anterior

`/spekko:init upgrade` converte a configuração, transforma os itens abertos do
roadmap na lista de entregas e não apaga nada. Termine antes a fatia que estiver
aberta.

| Antes | Agora |
|---|---|
| `/spekko:shape`, `build`, `adjust`, `close`, `quick`, `commit` | `/spekko:do`, ou suas palavras |
| `/spekko:explain`, `trace`, `sweep`, `spec` | é só pedir; o `spekko-lint` avisa sobre regras sem teste |
| presets, perfis e níveis de controle | o risco de cada pedido |
| experiência simplificada ou completa, tutorial | os modos `result` e `code` |
| autonomia no Git | o modo: `result` faz o merge do que você aceita, `code` deixa o merge com você |
| arquivos de roadmap e de fatia | a lista em `spekko/product.md`, e o Git |

O plugin se atualiza sozinho nos projetos configurados pelo `init`. À mão, num
terminal:

```
claude plugin marketplace update spekko
claude plugin update spekko@spekko
```

## Segurança

O hook de guarda roda antes das ferramentas de shell e de arquivo, nos projetos
que usam Spekko, mesmo que a sessão tenha sido aberta em outra pasta. Ele
bloqueia commit e push na branch principal, push forçado, comandos destrutivos e
o acesso aos caminhos protegidos. No modo `code`, também impede o agente de fazer
merge na principal; no modo `result`, permite um único comando exato, que faz o
merge de uma branch. Esperar o seu aceite é uma regra que o agente segue; o hook
não consegue conferir. Ele lê o comando como texto: evita acidentes, não é um
sandbox. Algumas empresas só permitem os próprios hooks, e nelas o guarda não
roda: o `/spekko:init` e o `/spekko:status` avisam.

## Testar uma cópia local

Para usar num projeto uma cópia do Spekko que está no seu computador, abra uma
sessão com `claude --plugin-dir <a cópia>`, ou instale com `claude plugin
marketplace add <a cópia>` e `claude plugin install spekko@spekko`. O
`/spekko:init` então deixa o plugin fora das configurações do projeto, para não
ligar a versão publicada, e marca a `spekko_version` com `+unreleased`.

## Licença

[MIT](../../LICENSE)
