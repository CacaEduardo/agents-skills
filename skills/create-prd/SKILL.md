---
name: create-prd
description: Cria ou atualiza o PRD de uma demanda grande em .specs/<slug>/_prd.md, a partir de texto livre, de um arquivo de prompts/ ou de um _idea.md. Estrutura a demanda, resolve lacunas de negócio com o dev e define requisitos com critérios de aceite. Use para iniciar uma feature ou produto maior, estruturar um pedido informal ou escrever requisitos. Não use para demandas menores (document-plan), desenho técnico (create-techspec) ou implementação.
argument-hint: "<demanda em texto livre, arquivo ou slug>"
---

# Create PRD

O PRD define o que será entregue, para quem e por quê, com critérios que o QA possa conferir. Não desenhe a solução técnica nem implemente. Escreva em pt-BR.

1. **Entenda a demanda.** A entrada pode ser texto solto, arquivo de `prompts/`, `_idea.md` ou um PRD existente (então atualize-o, preservando o que não mudou). Derive o `slug` em kebab-case e use `.specs/<slug>/`.
2. **Faça a triagem** pelos critérios de `.claude/skills/document-plan/references/triage.md`. Se couber em um plano, recomende `document-plan` e espere a decisão.
3. **Pesquise.** Veja no código como a área funciona hoje, quais regras já existem e quem consome; em busca ampla, use o agente `Explore`. Pesquise mercado ou concorrentes só quando isso puder mudar uma decisão de produto.
4. **Feche as lacunas.** Mostre em poucas linhas o que entendeu, o que existe hoje e os conflitos encontrados. Depois siga [references/question-protocol.md](references/question-protocol.md).
5. **Escolha a abordagem.** Havendo caminhos de produto realmente diferentes, apresente 2 ou 3, com a recomendação primeiro, e deixe o dev escolher.
6. **Escreva** `.specs/<slug>/_prd.md` pelo [references/prd-template.md](references/prd-template.md), com `Status: Rascunho`.
7. **Peça a revisão.** Aponte o arquivo, resuma escopo, premissas e questões em aberto, e ajuste até a aprovação. Então mude para `Status: Aprovado` e indique `/create-techspec <slug>`. Não repita o PRD inteiro na conversa.

## Critérios

- Não invente escopo, número, prazo ou regra. O que não foi confirmado vai para Questões em Aberto.
- Cada requisito tem ao menos um critério de aceite verificável. Cubra também erro, vazio e permissão quando existirem.
- Corte o que a primeira entrega não precisa e registre em Fora de Escopo ou como entrega posterior.
- Informação técnica dada pelo dev não se perde nem vira requisito: vai para Insumos para o TechSpec, para não ser perguntada de novo.
- ADR só para decisão de produto com alternativa real que alguém possa questionar depois. Use [references/adr-template.md](references/adr-template.md), em `.specs/<slug>/adrs/adr-NNN.md`.
