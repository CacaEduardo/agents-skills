---
name: final-verify
description: Exige evidência atual antes de afirmar que um trabalho está concluído, corrigido ou pronto para commit ou PR. Use ao encerrar uma implementação ou correção. Não use em planejamento, brainstorming ou antes de haver algo a verificar.
---

# Verificação final

Só afirme o que uma verificação feita **depois da última mudança** comprova.

1. **Descubra o que o repositório permite.** O `AGENTS.md` dele define os comandos e as proibições, e vence qualquer plano, task ou skill. Nunca rode algo proibido para obter evidência.
2. **Rode o que cobre a afirmação.** "Este teste passa" pede o teste; "concluído" pede todas as validações disponíveis para a área alterada.
3. **Confira contra o pedido**, item a item, e releia o `git diff`. Teste verde não prova requisito atendido, e relato de outro agente não é evidência.
4. **Se falhar, corrija a causa e rode de novo.** Separe falha nova de falha que já existia na base.
5. **Relate** o comando e o resultado real, e o que **não** foi verificado, com o passo a passo para o dev quando a checagem for dele.

Sem validação automática disponível (por exemplo, repositório onde a IA só pode validar a sintaxe), o resultado é "implementado, com validação manual pendente", não "concluído".
