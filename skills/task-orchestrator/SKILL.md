---
name: task-orchestrator
description: Executa todas as tasks pendentes de uma spec (.specs/<slug>/_tasks.md) em ondas de dependência, com um worktree e um agente worker por task, integração centralizada e verificação independente. Funciona em monorepo ou multi-repo. Use para executar uma spec inteira. Não use para uma task isolada (execute-task) nem para planos faseados (plan-orchestrator).
argument-hint: "<pasta-da-spec> [--max-parallel N]"
---

# Task Orchestrator

Leia `.claude/orchestrator/ENGINE.md` por inteiro e siga-o. Releia-o após uma compactação da conversa. Abaixo, só o que é próprio de specs.

## Entrada

`$ARGUMENTS`: pasta da spec, com `_tasks.md`, `task_NN.md` e ao menos um entre `_prd.md` e `_techspec.md`. `slug` = nome da pasta.

## De onde vêm as unidades

| Motor | Spec |
|---|---|
| Unidade | Task, com id `task_NN` |
| Status e dependências | `_tasks.md`; se divergir do frontmatter de `task_NN.md`, resolva antes de executar |
| `git_root` | Campo `git_root` de `task_NN.md`; em task antiga, os caminhos citados. Se ambíguo, pergunte no roteiro inicial |
| Tarefas, validação e critério de conclusão | `Subtasks`, `Tests` e `Success Criteria` da task |
| Restrições | `<requirements>`, ADRs vigentes e os trechos aplicáveis do PRD e do TechSpec |

No contexto, extraia do PRD e do TechSpec só o que a task usa e indique o caminho do resto. Task antiga que exija cobertura fixa ou testes de integração num repositório sem suporte: aplique a validação que o repositório permite e registre a diferença.

Contexto e report ficam em `.specs/<slug>/context_<unidade>.md` e `.specs/<slug>/report_<unidade>.md`.

## Como gravar o status

O valor é o mesmo na tabela de `_tasks.md` e no frontmatter de `task_NN.md`:

| Estado do motor | Valor |
|---|---|
| `pending` | `pending` |
| em andamento | `in_progress` |
| `done` | `completed` (`done` e `finished` antigos equivalem) |
| `manual_pending` | `manual_pending` |
| `blocked` | `blocked` |

A cada task integrada, marque em `task_NN.md` os itens com evidência e acrescente `## Resultado`, com branch, validação real, checagens manuais pendentes e divergências.

ADRs propostos viram `.specs/<slug>/adrs/adr-NNN.md`, pelo template do `create-techspec`, com link no `_techspec.md`.

Ao encerrar, sugira `/code-review` na branch entregue e `/qa-review <slug>` para conferir os critérios de aceite.
