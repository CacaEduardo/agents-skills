---
name: plan-orchestrator
description: Executa todas as fases pendentes de um plano do document-plan (.plans/<plan-slug>/README.md) em ondas de dependência, com um worktree e um agente worker por fase, integração centralizada e verificação independente. Funciona em monorepo ou multi-repo. Use para executar um plano inteiro. Não use para uma única fase (execute-phase-plan) nem para specs com tasks (task-orchestrator).
argument-hint: "<caminho-do-plano> [--max-parallel N]"
---

# Plan Orchestrator

Leia `.claude/orchestrator/ENGINE.md` por inteiro e siga-o. Releia-o após uma compactação da conversa. Abaixo, só o que é próprio de planos.

## Entrada

`$ARGUMENTS`: arquivo do plano ou sua pasta (então, `<pasta>/README.md`). `slug` = nome da pasta do plano.

## De onde vêm as unidades

| Motor | Plano |
|---|---|
| Unidade | Fase, com id `phase_NN` |
| Dependências, `git_root`, critério de conclusão | **Phase Outline** (`Depende de`, `Git root`, `Critério de Conclusão`) |
| Tarefas e validação | **Master Task List** (linhas da fase) e **Checklists por Fase**, quando houver |
| Restrições | **Invariants** e ADRs vigentes (ignore os substituídos ou descontinuados) |
| Comandos | **Comandos do Projeto** |

Plano sem `Depende de` ou `Git root`: proponha os valores no roteiro inicial e confirme com o dev antes de executar.

Contexto e report ficam em `.plans/<slug>/context_<unidade>.md` e `.plans/<slug>/report_<unidade>.md`.

## Como gravar o status

| Estado do motor | Phase Outline | Tasks da fase |
|---|:---:|---|
| `pending` | ⏳ | `[ ]` |
| em andamento | 🔄 | `[~]` |
| `done` | ✅ | `[x]` |
| `manual_pending` | 🔍 | `[x]`; `[~]` na que espera checagem |
| `blocked` | ⚠️ | `[!]` na que falhou |

A cada fase integrada, atualize também: checklist da fase, uma entrada nova e curta no **Progress Log** (branch, resumo, arquivos, validação real), **Deferred / Blocked** (com as validações manuais) e o cabeçalho, com um `Resume Point` que um agente sem histórico entenda. O Progress Log só recebe acréscimos.

ADRs propostos viram `.plans/<slug>/adrs/adr-NNN.md`, pelo template do `document-plan`, com linha na tabela do plano e link `adrs/adr-NNN.md`.

`Status: Done` exige todas as fases ✅. Restando 🔍, use `Paused` e diga no `Resume Point` o que o dev precisa checar.

Se o plano passar dos limites de "Plano que cresceu" em `.claude/skills/document-plan/references/triage.md`, avise o dev no fim da onda, sem interromper a execução.

Ao encerrar, sugira `/code-review` na branch entregue.
