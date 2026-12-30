# Triagem: direto, plano ou spec

A triagem recomenda; o dev decide. Diga a trilha e o motivo em uma ou duas frases, sem formulário.

| Trilha | Quando |
|---|---|
| **Direto** | Mudança pequena e clara, que cabe em uma sessão. Implemente sem documento |
| **Plano** (`document-plan`) | O que fazer está claro; falta organizar o como. Até cerca de 6 fases |
| **Spec** (`create-prd` → `create-techspec` → `create-tasks`) | Demanda bem maior, conforme abaixo |

Recomende spec se houver dúvida relevante de produto (para quem, o quê, qual regra vale) **ou** ao menos dois destes sinais:

- mais de 6 fases;
- 3 ou mais repositórios;
- contrato novo ou alterado entre sistemas mantidos ou publicados separadamente;
- migração de dados, ou o mesmo trabalho repetido por cliente ou módulo;
- entrega em várias etapas, ao longo de semanas ou com mais de uma pessoa.

Demanda técnica grande, sem dúvida de produto, pode começar direto no `create-techspec`.

## Plano que cresceu

Avise o dev quando o plano passar de 8 fases, 8 ADRs ou cerca de 60 KB. Avise uma vez por limite, sem interromper o que já está rodando, e ofereça:

- **Dividir:** encerrar este plano no resultado já entregue e abrir outro para o restante.
- **Virar spec:** criar `.specs/<slug>/` com o que falta. O plano fica como histórico, com link para a spec, e as fases prontas não são refeitas.
- **Seguir assim**, se faltar pouco.
