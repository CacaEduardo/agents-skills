---
name: execute-task
description: Executa uma única task de spec (.specs/<slug>/task_NN.md) na conversa atual, da leitura à validação e ao tracking. Use quando o dev pedir para executar uma task específica. Não use para a spec inteira (task-orchestrator), fases de plano (execute-phase-plan) nem trabalho sem arquivo de task.
argument-hint: "<caminho de task_NN.md> [--commit]"
---

# Execute Task

1. **Contexto.** Leia a task, os trechos do `_prd.md` e do `_techspec.md` que ela cita, os ADRs relacionados, `_tasks.md` e os `AGENTS.md` da raiz e do repositório. Pare e relate se uma dependência não estiver `completed` ou `manual_pending`, ou se task, TechSpec e ADR se contradisserem.
2. **Ponto de partida.** Confira a branch e as alterações não commitadas, sem mexer no que não é seu. Rode as validações permitidas para separar falha antiga de falha nova. Marque a task como `in_progress`.
3. **Implemente** só o escopo da task, no padrão do código vizinho, removendo o que a mudança deixar sem uso. O que surgir fora do escopo vira nota.
4. **Valide** com `final-verify`, cobrindo cada item de `Tests` e `Success Criteria`. Comando proibido pelo `AGENTS.md` não é executado, mesmo que conste na task: vira validação manual do dev, com passo a passo.
5. **Registre** seguindo [references/tracking-checklist.md](references/tracking-checklist.md).
6. **Commit** só com `--commit` ou pedido do dev: um commit local, apenas com arquivos da task. Nunca faça push.

Encerre com o que mudou, a evidência, o que falta o dev validar e a próxima task liberada.
