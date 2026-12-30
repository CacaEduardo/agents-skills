# Tracking da task

1. Em `task_NN.md`, marque só os itens com evidência.
2. Acrescente `## Resultado`: validações executadas com resultado real, checagens manuais pendentes, divergências e notas.
3. Defina o status, com o mesmo valor no frontmatter e em `_tasks.md`:
   - `completed`: tudo implementado e verificado.
   - `manual_pending`: implementado e com validações automáticas verdes; falta só o dev validar.
   - `blocked`: não dá para seguir; registre a causa.
   - `in_progress`: qualquer outro caso.
4. Decisão estrutural nova vira ADR novo em `adrs/`. ADR existente não é reescrito: marque o antigo como substituído.
