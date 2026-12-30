---
name: create-techspec
description: Cria ou atualiza a especificação técnica de uma demanda grande em .specs/<slug>/_techspec.md, traduzindo o PRD em arquitetura, contratos, dados, validação e ordem de construção ancorados no código real. Use quando houver um PRD aprovado ou uma demanda técnica grande sem dúvida de produto. Não use para demandas menores (document-plan), requisitos (create-prd), quebra em tasks (create-tasks) ou implementação.
argument-hint: "<slug ou pasta da spec>"
---

# Create TechSpec

O TechSpec registra as decisões que várias tasks vão compartilhar: limites, contratos, dados, riscos e ordem. Não implemente. Escreva em pt-BR.

1. **Leia** `.specs/<slug>/_prd.md` e os ADRs. Os Insumos para o TechSpec já são decisões do dev: não pergunte de novo. Sem PRD, siga com a demanda descrita e registre isso no resumo; se faltar definição de produto, recomende `create-prd`. Se já houver `_techspec.md`, atualize-o preservando o que não mudou.
2. **Investigue o código.** Leia os `AGENTS.md` da raiz e dos repositórios afetados. Mapeie padrões, pontos de integração e **todos** os consumidores do que vai mudar, inclusive chamadas por string, rota ou include entre repositórios. Em busca ampla, use agentes `Explore` em paralelo, um por repositório ou área.
3. **Resolva o que falta.** Decida o que o código e os padrões já respondem. Leve ao dev só o que muda contrato, dado, custo, risco ou prazo, pela ferramenta interativa: opções concretas, recomendada primeiro, perguntas independentes agrupadas. Se houver arquiteturas realmente diferentes, compare 2 ou 3.
4. **Escreva** `_techspec.md` pelo [references/techspec-template.md](references/techspec-template.md), com `Status: Rascunho`.
5. **Confira** que cada `RF` do PRD tem um lugar no desenho e que nada no desenho está sem requisito ou necessidade técnica.
6. **Peça a revisão.** Aponte o arquivo, resuma decisões, trade-offs e riscos, e ajuste até a aprovação. Então mude para `Status: Aprovado` e indique `/create-tasks <slug>`. Não repita o documento na conversa.

## Critérios

- A solução mais simples que atende ao PRD e segue o padrão do repositório. Componente, camada ou dependência nova precisa de motivo.
- Código só para contrato ou estrutura que várias tasks usam, curto e na linguagem do repositório.
- A validação respeita o que cada `AGENTS.md` permite. O que só o dev pode fazer (SQL, deploy, teste em tela) aparece como passo dele, na ordem certa.
- Mudança de contrato diz como os consumidores atuais continuam funcionando durante a publicação e como voltar atrás.
- ADR para decisão estrutural com alternativa real que alguém possa questionar depois. Use [references/adr-template.md](references/adr-template.md), em `.specs/<slug>/adrs/adr-NNN.md`, e aponte do TechSpec sem repetir o conteúdo.
