---
name: create-tasks
description: Quebra uma spec aprovada (.specs/<slug>/ com _techspec.md ou _prd.md) em _tasks.md e arquivos task_NN.md independentes, com repositório, dependências, arquivos reais e validação permitida. Use quando houver TechSpec ou PRD pronto para virar trabalho executável, ou para completar tasks existentes. Não use para planos em .plans/ (document-plan), requisitos, desenho técnico ou execução.
argument-hint: "<slug ou pasta da spec>"
---

# Create Tasks

Cada task é entregue a um agente que não viu esta conversa e trabalha em um worktree isolado. Ela precisa bastar para ele começar certo e provar que terminou. Escreva em pt-BR.

1. **Leia** `_prd.md`, `_techspec.md`, os ADRs e os `AGENTS.md` dos repositórios afetados. Sem PRD nem TechSpec, pare e indique qual criar. Só com PRD, avise que falta o desenho técnico e recomende `create-techspec`; siga se o dev preferir, registrando as lacunas nas tasks.
2. **Confirme no código** os arquivos, consumidores e testes de cada parte. Em spec grande, use agentes `Explore` em paralelo, um por repositório ou área, não um por task. Se o código contradisser o TechSpec, leve ao dev antes de quebrar.
3. **Proponha a quebra** em uma tabela: título, repositório, complexidade, dependências e requisitos atendidos. Mostre também as ondas que resultam dela. Ajuste até a aprovação.
4. **Escreva** `_tasks.md` e os `task_NN.md`, pelo [references/task-template.md](references/task-template.md) e com os campos de [references/task-context-schema.md](references/task-context-schema.md).
5. **Confira:** todo `RF` da entrega coberto, nenhum ciclo, numeração igual entre `_tasks.md` e arquivos, caminhos existentes (ou marcados como novos).
6. **Indique a execução:** `/task-orchestrator .specs/<slug>/` para tudo, ou `/execute-task` para uma task.

Tasks que já existem são atualizadas sem perder status nem resultado.

## Como quebrar

- **Um repositório por task.** Mudança que cruza repositórios vira tasks ligadas por dependência, com o contrato definido no TechSpec.
- **Resultado inteiro:** a task termina com o repositório funcionando e algo verificável. Junte o que só faz sentido junto; separe o que passaria de uns 7 arquivos ou de um objetivo.
- **Paralelismo real:** tasks sem dependência entre si não tocam os mesmos arquivos. Se tocarem, declare a dependência.
- **Validação junto:** testes ficam na task que muda o comportamento. Não exija o que o `AGENTS.md` proíbe à IA, nem crie suíte onde não existe sem o dev pedir.
- **Trabalho do dev** (SQL, deploy, console externo) é uma task própria, com `type: infra`, título iniciado por "[dev]" e o roteiro completo.

Complexidade: `low` até 1 arquivo e lógica direta; `medium` de 2 a 4 arquivos; `high` 5 ou mais, ou integração delicada; `critical` alto risco de quebrar produção ou outros sistemas.

## `_tasks.md`

```markdown
# [Nome] — Lista de Tarefas

| # | Title | Repo | Status | Complexity | Dependencies |
|---|-------|------|--------|------------|--------------|
| 01 | [Título] | [git_root] | pending | medium | — |
| 02 | [Título] | [git_root] | pending | low | task_01 |
```
