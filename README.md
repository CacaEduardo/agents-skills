# Agents Skills

Skills, agents, hooks e motor de orquestração do Claude Code, com um CLI para instalar em qualquer projeto.

## Instalação

Na raiz do projeto:

```bash
# Escolher as skills em uma lista
npx github:CacaEduardo/agents-skills

# Instalar tudo, sem perguntas
npx github:CacaEduardo/agents-skills --all
```

Na lista: **↑ ↓** navega, **espaço** marca, **A** marca todas, **I** inverte, **Enter** confirma.

Para atualizar, rode de novo. Arquivos com o mesmo nome são sobrescritos, então mudanças feitas direto na cópia instalada se perdem. Arquivos seus com outros nomes não são tocados.

## O que é instalado

```
seu-projeto/
└── .claude/
    ├── skills/         # as skills escolhidas
    ├── agents/         # orchestrator-worker e orchestrator-verifier
    ├── hooks/          # guard_bash.py, trava de comandos dos agents
    └── orchestrator/   # ENGINE.md (regras) e orq.sh (operações Git)
```

`agents/`, `hooks/` e `orchestrator/` só são instalados junto com `plan-orchestrator` ou `task-orchestrator`. Skills que dependem de outra a trazem junto.

## Skills

**Demanda pequena ou média**

- `document-plan`: cria e mantém um plano em fases em `.plans/<slug>/`
- `execute-phase-plan`: executa uma fase do plano
- `plan-orchestrator`: executa o plano inteiro, com fases em paralelo

**Demanda grande**

- `create-prd`: requisitos, em `.specs/<slug>/_prd.md`
- `create-techspec`: desenho técnico
- `create-tasks`: quebra a spec em tasks
- `execute-task`: executa uma task
- `task-orchestrator`: executa todas as tasks, em paralelo quando possível

**Conferência**

- `qa-review`: confere a entrega contra os critérios de aceite
- `review-pr`: revisa uma PR; aprova e faz o merge, ou pede mudanças
- `final-verify`: exige evidência antes de dizer que está pronto

**Apoio**

- `reverse-requirements`: extrai a regra de negócio de código existente
- `setup-claude-md`: cria ou atualiza o `CLAUDE.md`
- `setup-pre-commit`: configura Husky e lint-staged
- `write-a-skill`: cria skills novas

## Trava de comandos

Os agents do orquestrador passam pelo `hooks/guard_bash.py`. Ela não vale para a conversa principal nem para as outras skills.

| Bloqueio | Dá para liberar? |
|---|---|
| `git push` e `gh` que altera algo | Não |
| Clientes de banco (`mysql`, `psql`, `mongosh`...) | Sim, com `db_client` |
| `curl` que grava (POST, PUT, PATCH, DELETE) | Sim, com `http_write` |

Tudo o mais é permitido, em qualquer linguagem. Para ajustar ao seu projeto, crie `.claude/guard.json`. O instalador nunca cria nem altera esse arquivo.

```json
{
  "allow": ["http_write"],
  "block": [
    {
      "commands": ["terraform"],
      "except": ["plan"],
      "reason": "só terraform plan é permitido; o apply é do dev."
    }
  ]
}
```

- `commands`: nomes de comando ou expressões regulares
- `except`: primeiro argumento que continua liberado
- `only_in` e `allow_in`: pastas em que o bloqueio vale, ou não vale
- `reason`: mensagem que o agent recebe

Arquivo inválido bloqueia todos os comandos dos agents até ser corrigido.

## Migração da versão 1

A versão 1 instalava em `.agents/skills/`. Agora tudo vai para `.claude/`, onde o Claude Code lê. Depois de instalar, remova de `.agents/skills/` as skills antigas.

Foram removidas:

| Skill | Use no lugar |
|---|---|
| `execute-orchestrated-task`, `execute-orchestrated-plan-phase` | agent `orchestrator-worker`, chamado pelos orquestradores |
| `review-round` | `/code-review` e `qa-review` |
| `fix-reviews` | `/code-review --fix` |
| `prd-base-prompt-from-input` | `create-prd` |
| `workflow-memory` | o histórico fica nas tasks, no plano e nos ADRs |

## Requisitos

- Node.js 18 ou superior, para instalar
- Git, Bash e Python 3, para os orquestradores
- `gh` autenticado, para a `review-pr`

## Contribuindo

Veja [DEVELOPMENT.md](DEVELOPMENT.md).
