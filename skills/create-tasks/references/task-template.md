# Template de Task

Quem executa recebe este arquivo sem o histórico da conversa. Aponte para o TechSpec em vez de copiá-lo.

```markdown
---
status: pending
title: [Título]
type: [frontend | backend | mobile | docs | test | infra | refactor | chore | bugfix]
complexity: [low | medium | high | critical]
git_root: [pasta do repositório, relativa à raiz do workspace]
dependencies: [task_01, task_02]
---

# Task NN: [Título]

## Overview
[O que entrega e por quê, em duas ou três frases. Requisitos atendidos: RF-01, RF-03.]

<requirements>
- [Comportamento ou restrição verificável, específico desta task]
</requirements>

## Subtasks
- [ ] NN.1 [Resultado a alcançar, não o passo a passo]

## Implementation Details
[Pontos de integração, pegadinhas do código e seção do TechSpec a seguir]

### Relevant Files
- `caminho/real` — [o que muda ou por que ler]

### Dependent Files
- `caminho/real` — [consumidor que precisa continuar funcionando]

### Related ADRs
- [ADR-NNN: Título](adrs/adr-NNN.md) — [efeito nesta task]

## Tests
- Automáticos (a IA executa):
  - [ ] `[comando permitido no repositório]` → [resultado esperado]
  - [ ] [Caso — ex.: "ID inexistente retorna 404"], quando houver suíte
- Manuais (o dev executa; omita se não houver):
  - [ ] [Passo a passo e resultado esperado]

## Success Criteria
- [Resultado observável; cite o CA do PRD quando couber]
- Validações automáticas sem falhas novas
```

Omita `Dependent Files` e `Related ADRs` quando vazios. Use `dependencies: []` quando não houver dependência.
