# Template de PRD

Seções marcadas com * são obrigatórias. Omita as demais quando não houver conteúdo real. Mantenha os IDs estáveis: TechSpec, tasks e QA apontam para eles.

```md
# PRD — [Nome]

**Status:** Rascunho | Aprovado
**Origem:** [arquivo ou pedido]

## Visão Geral *
[Problema, para quem e por que agora. Um ou dois parágrafos.]

## Objetivos *
- [Resultado esperado e como será medido. Sem número real, diga o sinal observável; não invente meta.]

## Usuários e Permissões
- [Quem usa, em que situação, o que pode e o que não pode ver ou fazer]

## Requisitos *
### RF-01 — [Nome] (primeira entrega | depois)
[O que o usuário consegue fazer e as regras de negócio, com exceções.]

Critérios de aceite:
- CA-01.1 — Dado [contexto], quando [ação], então [resultado].

## Experiência do Usuário
[Fluxo principal e estados de carregamento, vazio e erro]

## Fora de Escopo *
- [Item e motivo]

## Entregas
[Só se houver mais de uma: o que entra em cada e o que libera a próxima]

## Restrições
- [Prazo, compliance, privacidade, cliente ou sistema que precisa continuar funcionando]

## Riscos
- [Risco de negócio ou adoção e resposta]

## Insumos para o TechSpec
[Definições técnicas já dadas pelo dev: onde fica, integrações, contratos de API, dados, proibições. Registro do que foi dito, sem proposta nova.]

## Decisões
- [Decisão e motivo em uma linha, ou link: [ADR-NNN: Título](adrs/adr-NNN.md)]

## Questões em Aberto *
- [Pergunta, quem responde e o que ela bloqueia. Ou "Nenhuma".]
```
