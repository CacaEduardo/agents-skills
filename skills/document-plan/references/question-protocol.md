# Perguntas do plano

Pergunte só o que o código, os `AGENTS.md` e a conversa não respondem. Zero perguntas é um resultado válido; mais de quatro costuma indicar falta de descoberta ou demanda de spec.

- Use a ferramenta interativa. Agrupe perguntas independentes na mesma chamada; separe a que depende da resposta anterior.
- Dê opções concretas, com caminhos e nomes reais, e a recomendada primeiro.
- O que tiver padrão óbvio, assuma e registre no plano como premissa.

Pontos que costumam depender do dev:

- **Resultado:** o que prova que acabou.
- **Escopo:** o que fica de fora.
- **Invariants:** contrato, dado ou comportamento em produção que não pode mudar.
- **Validação manual:** o que só ele consegue checar, e onde.
- **Git:** base diferente do padrão do repositório, ou trabalho em andamento que conflita.
- **Reversão:** como voltar atrás, quando houver risco em produção.
