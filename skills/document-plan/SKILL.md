---
name: document-plan
description: Cria e mantém um plano de implementação faseado em .plans/<plan-slug>/README.md, ancorado no código real, para demandas pequenas e médias. Avisa quando a demanda é grande e pede spec. Com --update, relê o código e atualiza status, log e decisões. Use para planejar um trabalho técnico. Não use para demandas grandes ou com dúvida de produto (create-prd) nem para executar (execute-phase-plan, plan-orchestrator).
argument-hint: "<demanda ou slug> [--update]"
---

# Document Plan

O plano é a fonte de verdade para agentes que vão executá-lo sem o histórico desta conversa. Vale pelo que o código não diz: resultado esperado, limites, ordem, validação e decisões.

Não implemente nada aqui. Escreva em pt-BR, com caminhos, símbolos e comandos reais.

## Criar

1. **Descubra.** Leia os `AGENTS.md` da raiz e dos repositórios afetados. Localize arquivos, símbolos, consumidores e testes; em busca ampla, use o agente `Explore`. Identifique o `git_root` de cada área e os comandos que a IA pode rodar ali. Pesquise fora só se depender de API ou serviço externo que o repositório não explique.
2. **Faça a triagem** por [references/triage.md](references/triage.md). Se não for caso de plano, recomende a outra trilha e espere a decisão.
3. **Resuma e pergunte.** Mostre em poucas linhas o que encontrou e siga [references/question-protocol.md](references/question-protocol.md).
4. **Escolha a abordagem.** Havendo caminhos realmente diferentes, apresente 2 ou 3, com a recomendação primeiro, e deixe o dev escolher. Se só um fizer sentido, diga qual e siga.
5. **Escreva** `.plans/<plan-slug>/README.md` pelo [templates/PLAN_TEMPLATE.md](templates/PLAN_TEMPLATE.md), com `Status: Planning`. `plan-slug` = `YYYYMMDD-<kebab-case>`, salvo slug dado pelo dev. Se a pasta já tiver plano, atualize-o; nunca sobrescreva progresso.
6. **Peça a revisão.** Aponte o arquivo, resuma fases, premissas e riscos, e ajuste até a aprovação. Não repita o plano inteiro na conversa.
7. **Indique a execução:** `/plan-orchestrator <plano>` para tudo, ou `/execute-phase-plan <plano> <fase>` para uma fase por vez.

## O que um bom plano tem

- **Fases** com resultado verificável, um único `git_root`, dependências explícitas e critério de conclusão observável. Fases sem dependência entre si não tocam os mesmos arquivos.
- **Tasks** que citam o arquivo real. Se você não localizou o que a task muda, a descoberta não terminou.
- **Validação** com comando exato e resultado esperado. O que o `AGENTS.md` proíbe à IA entra como passo do dev, com roteiro: SQL, deploy, teste em tela.
- **Invariants** específicos desta demanda, não regras que já estão nos `AGENTS.md`.
- **Só o necessário** ao resultado. O que foi cortado vai para Deferred, com o motivo.
- Seções do template sem conteúdo útil são omitidas, exceto **Phase Outline**, **Master Task List**, **Progress Log** e **Comandos do Projeto**, que os executores leem.

## ADR

Crie um ADR quando houve alternativa real e alguém poderia questionar a escolha depois: contrato, modelo de dados, migração, dependência nova, compatibilidade. Plano sem ADR é normal; escolha menor cabe em uma linha do plano.

Use [references/adr-template.md](references/adr-template.md), em `.plans/<plan-slug>/adrs/adr-NNN.md`, com link `adrs/adr-NNN.md` na tabela do plano.

## Atualizar (`--update`)

Siga [references/update-protocol.md](references/update-protocol.md): status só avança com evidência no código, o Progress Log só recebe acréscimos e decisão trocada gera ADR novo. Confira também os limites de "Plano que cresceu", na triagem.
