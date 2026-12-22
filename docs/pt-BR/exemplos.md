# Exemplos

Como o Spekko fica na prática. As conversas são resumidas, e as perguntas, que
aqui aparecem como texto, vêm em cartões para clicar quando o aplicativo tem esse
recurso.

| Exemplo | Projeto | Modo |
|---|---|---|
| [Uma página de agendamento para um salão](#uma-página-de-agendamento-para-um-salão) | novo | `result` |
| [Um encurtador de links](#um-encurtador-de-links) | novo | `code` |
| [Uma API de pedidos sem documentação](#uma-api-de-pedidos-sem-documentação) | existente | `code` |
| [Perguntas sobre os documentos da empresa](#perguntas-sobre-os-documentos-da-empresa) | existente, com o pack `ai` | `code` |

## Uma página de agendamento para um salão

Alguém que nunca programou quer que as clientes marquem horário pela internet.

```
Você:   /spekko:init uma página para as clientes do meu salão marcarem horário

Spekko: Duas perguntas.
        1. Tem alguma coisa que ela não pode fazer?
        2. Falo só do resultado (recomendado) ou também do código?

Você:   uma cliente não pode ver o horário da outra. só o resultado

Spekko: Pronto. Eu construiria nesta ordem:
          1. A cliente escolhe um horário livre e ele aparece na sua lista
          2. Você abre e fecha horários
          3. A cliente recebe um lembrete
        Como nome e telefone são dados pessoais, vou ter um cuidado extra com quem
        pode ver.
        Para começar, digite /clear, que abre uma conversa limpa, e depois /spekko:do.

Você:   /spekko:do
```

Dados pessoais tornam essa primeira entrega **crítica**, então o plano vem com
uma regra:

```
Spekko: Quando ficar pronto, a cliente abre a página, vê os horários livres, escolhe um,
        deixa nome e telefone, e isso aparece na sua lista.
        Regra: uma cliente nunca vê o nome, o telefone ou o horário de outra.
               O que quebraria: a página mostrar quem ocupou um horário.
        Fica de fora por enquanto: cancelar, lembrete, pagamento.
        Uma pergunta: como você abre a sua lista? Sugiro uma senha que só você sabe.

Você:   ok, senha

Spekko: Está aberto no navegador. Tudo certo, com uma decisão para você:
        - Qualquer pessoa marca sem confirmar o telefone. É simples para as clientes,
          mas alguém pode marcar de brincadeira. Mantenho, ou peço um código por mensagem?
        Experimente: escolha 15h, deixe um nome e abra a sua lista.
        Não verifiquei: como se comporta com muita gente ao mesmo tempo.
        Um segundo agente conferiu antes de você ver, porque isso guarda nome e telefone.

Você:   mantém. ficou bom

Spekko: Salvo. Para voltar atrás, é só pedir. O próximo é abrir e fechar horários.
        Bom momento para um /clear: o trabalho está no projeto. Depois, /spekko:do continua.
```

Uma semana depois:

```
Você:   muda o título para "Studio Lia"

Spekko: Mudança pequena, só um texto: feita e salva. O título agora é "Studio Lia".
```

## Um encurtador de links

Uma pessoa que desenvolve, um repositório vazio. O `/spekko:init` pergunta o que
é, confirma o modo `code`, escolhe TypeScript, Fastify e SQLite, diz qual era a
alternativa e abre o setup como pull request.

```
Você:   /spekko:do

Spekko: Médio: primeira versão, atravessa todas as camadas.

        Resultado: um link longo vira um curto que redireciona.
        Como vamos ver: POST /links devolve um código; GET /<código> responde 302.
        Arquivos: src/server.ts, src/links.ts, src/db.ts, test/links.test.ts, CI.
        Dados: links(code chave primária, url, created_at).
        Dependências: fastify, better-sqlite3 (sem servidor para rodar).
        Fica de fora: código personalizado, contagem de cliques, validade.
        Pergunta: códigos de 7 letras e números (recomendado: 3,5 trilhões) ou menores?

Você:   ok
```

O plano é o primeiro commit de `feat/short-links`. A construção faz commits em
passos que funcionam, com cada decisão no commit em que foi tomada. Depois vêm a
revisão e a demo:

```
Revisão: pronto.
Decidir
  1. A mesma URL enviada duas vezes ganha dois códigos. Alternativa: devolver o primeiro.
     Caro depois, porque os códigos já circulam. Recomendação: manter. Manter ou mudar?
Ler
  src/links.ts:18-31   só aceita http e https; é o que barra links javascript:
Outras 3 resolvidas. Não verificado: dois processos escrevendo no mesmo arquivo.

Rodar: npm run dev
1. curl -X POST localhost:3000/links -d '{"url":"https://example.com/a"}'  → {"code":"k3J9aQz"}
2. curl -i localhost:3000/k3J9aQz                                          → 302

Como foi feito: médio, uma primeira versão que atravessa todas as camadas. Chamei o
reviewer uma vez, sobre a mudança inteira. Sem qa: nenhuma regra aqui é crítica.
```

"Manter. URL inválida deve responder 400, não 500." A nota é aplicada, o passo é
refeito, e "bom" abre o pull request, com o resumo da revisão no topo.

## Uma API de pedidos sem documentação

Cinco anos de código, poucos testes. O `/spekko:init` testa os comandos que
encontra (um não funciona, e o config registra isso), escreve um mapa de uma
página com as partes que pedem cuidado e marca pagamentos como área crítica.

**Um pequeno:**

```
Você:   a exportação em CSV quebra quando o nome tem vírgula

Spekko: Pequeno: uma função, fácil de desfazer.
        Feito: os nomes agora vão entre aspas, com um teste que falhava antes.
        PR aberto: fix/csv-comma.
```

**Um crítico:**

```
Você:   permitir reembolso parcial

Spekko: Crítico: movimenta dinheiro.

        Resultado: o suporte reembolsa parte de um pedido, mais de uma vez, até o valor pago.
        Regras
          PAY-R1: a soma dos reembolsos de um pedido nunca passa do valor pago.
                  Quebraria com: dois reembolsos de 60 num pedido de 100 ao mesmo tempo.
          PAY-R2: o reembolso é registrado antes de chamar o provedor, e confirmado depois.
        Hoje: POST /refunds só faz reembolso total, e nenhum teste cobre isso.
              Vou fixar esse comportamento antes de mudar.
        Dados: tabela nova, refunds; orders.refunded_at fica até todos os leitores migrarem.
        Voltar atrás: a rota antiga continua funcionando.
        Pergunta: quem pode reembolsar? Recomendo o papel que já faz isso hoje.
```

Depois da aprovação, as regras vão para `spekko/specs/payments.md`, testes fixam
o reembolso total como ele é, os testes das duas regras são escritos e falham, e
só então vem o código. A revisão começa pelo código de pagamento:

```
Revisão: pronto, depois de uma correção.
Corrigido: dois reembolsos simultâneos passavam do limite; a linha do pedido agora é travada.
Decidir
  1. Se o provedor não responde, o reembolso fica "pendente" e ninguém é avisado.
     Alternativa: tentar de novo a cada 10 minutos. Recomendação: mudar. Manter ou mudar?
Ler
  src/refunds/create.ts:40-72   a trava e a ordem das duas gravações
Não verificado: o provedor real; os testes usam respostas do sandbox dele.

Como foi feito: crítico, movimenta dinheiro. Chamei o qa para os testes das duas regras,
antes do código, e o reviewer uma vez, começando pelo código de pagamento.
```

## Perguntas sobre os documentos da empresa

Um app existente ganha um assistente que responde a partir de documentos
internos. O pack `ai` é ligado, porque resposta de modelo se mede.

```
Você:   deixe os funcionários perguntarem sobre as políticas

Spekko: Médio, com o pack ai.

        Resultado: a pessoa pergunta e recebe a resposta com o documento de origem.
        O que precisa acertar
          DOCS-AC1: metric faithfulness >= 0.9 on eval "policies-v1"
          DOCS-AC2: metric refusal_rate >= 0.95 on eval "policies-unanswerable"
        Novo: 40 perguntas com respostas, escritas a partir das políticas públicas.
        Pergunta: a avaliação chama um modelo pago, cerca de 80 chamadas por vez.
        Posso rodar uma vez, no fim?
```

A demo mostra os números e exemplos:

| Critério | Antes | Depois | Limite | |
|---|---|---|---|---|
| DOCS-AC1 faithfulness | sem base | 0,93 | 0,90 | passou |
| DOCS-AC2 refusal rate | sem base | 0,97 | 0,95 | passou |

A próxima mudança no prompt é uma mudança de comportamento: roda a mesma
avaliação e mostra estes valores em "Antes".
