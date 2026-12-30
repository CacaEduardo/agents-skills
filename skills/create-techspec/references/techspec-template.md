# Template de TechSpec

Seções marcadas com * são obrigatórias. Omita as demais quando não se aplicarem. Mantenha os títulos: as tasks apontam para eles.

````md
# TechSpec — [Nome]

**Status:** Rascunho | Aprovado
**PRD:** [_prd.md](_prd.md)

## Executive Summary *
[Solução em um ou dois parágrafos e o principal trade-off]

## System Architecture *
[Componentes, em qual repositório ficam, responsabilidade e fluxo de dados. Diagrama Mermaid só se ajudar.]

### Requirements Coverage *
| Requisito | Onde é atendido |
|---|---|
| RF-01 | [componente, arquivo ou rota] |

## Implementation Design *

### Core Interfaces
[Contratos usados por mais de uma task, na linguagem do repositório]

### Data Models
[Entidades, tabelas e campos; o que é novo e o que muda]

### API Endpoints
[Método, rota, autenticação, entrada, saída e erros]

## Integration Points
[Serviço externo ou outro sistema: autenticação, falha, timeout e retentativa]

## Impact Analysis *
| Área ou consumidor | O que muda | Risco | Ação |
|---|---|---|---|

## Validation *
| Repositório | A IA executa | O dev executa |
|---|---|---|
| [repo] | `[comando permitido]` | [roteiro: tela, SQL, endpoint que grava] |

[Cenários críticos e casos de borda a cobrir]

## Rollout
[Ordem de publicação entre repositórios, passos manuais do dev, compatibilidade durante a transição e reversão]

## Build Order *
1. [Passo] — [repositório] — sem dependência
2. [Passo] — [repositório] — depende de 1

## Known Risks
- [Risco, sinal de que ocorreu e resposta]

## Architecture Decision Records
- [ADR-NNN: Título](adrs/adr-NNN.md) — [resumo em uma linha]
````
