---
name: qa-review
description: Verifica uma demanda implementada contra os critérios de aceite do PRD, TechSpec e tasks (.specs/<slug>/) ou de um plano (.plans/<slug>/), testando o que é permitido e entregando ao dev o roteiro do resto. Gera bugs.md e, a pedido, só o roteiro em execute_qa.md. Use após a implementação ou quando pedirem QA. Não use para revisar qualidade de código (/code-review) nem para corrigir bugs.
argument-hint: "<slug ou pasta> [--roteiro]"
---

# QA Review

Responda se o que foi pedido foi entregue, com evidência. Não altere código nem os documentos da demanda. Escreva em pt-BR.

1. **Reúna os critérios.** Na spec, os `CA` do `_prd.md`, os contratos do `_techspec.md` e o `Success Criteria` das tasks. No plano, o resultado observável, os invariants e o critério de conclusão das fases. Localize também as validações manuais já pendentes.
2. **Localize a entrega:** a branch `orchestrator/<slug>` ou a que o dev indicar. Confira o que foi implementado contra o escopo, inclusive o que ficou de fora.
3. **Separe o que você pode testar.** Leia os `AGENTS.md`. Onde o banco for o de produção, não rode nem acione nada que grave, envie e-mail ou dispare robô, nem pela tela. O que não puder testar vira roteiro para o dev. Combine com ele ambiente e acesso; nunca procure nem invente credenciais.
4. **Teste** por critério: fluxo principal, erro, vazio, permissão e consumidores existentes. Em tela, salve capturas em `qa-screenshots/NN-descricao.png`, sem dados pessoais ou credenciais.
5. **Escreva `bugs.md`** na pasta da demanda e diga o veredito.

Com `--roteiro`, pare após o passo 3 e grave só `execute_qa.md`: ambiente, critério, passos, resultado esperado e quem executa. Se ele já existir, siga-o.

## `bugs.md`

```md
# QA — [Nome]
**Data:** AAAA-MM-DD · **Branch:** [branch] · **Veredito:** aprovado | reprovado | parcial

## Critérios
| Critério | Resultado (ok, falhou, não verificado) | Evidência |

## Bugs
### BUG-01 — [Título] (crítico | alto | médio | baixo)
[Passos, esperado, obtido, evidência e local provável no código]

## Desvios do pedido
## Para o dev validar
[Passo a passo e resultado esperado]
```

- `aprovado`: todos os critérios ok. `reprovado`: algum falhou. `parcial`: nada falhou, mas há critério não verificado.
- Nova rodada atualiza o mesmo arquivo: confira primeiro os bugs anteriores e preserve os IDs.
- Havendo bugs, ofereça transformá-los em tasks (`create-tasks`) ou em uma fase do plano (`document-plan --update`).
