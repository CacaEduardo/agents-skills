# Motor de orquestração

Regras comuns ao `plan-orchestrator` (unidade = fase) e ao `task-orchestrator` (unidade = task). Cada skill define só onde ler as unidades e onde gravar o status. Correção de fluxo entra aqui, nunca nas duas skills.

## Regras fixas

- Nunca faça push, nem checkout ou commit no diretório principal de um repositório. Tudo acontece em `.worktrees/<slug>/`.
- Só o orquestrador escreve o documento de tracking e numera ADRs.
- Uma unidade só conta como integrada depois do `integrate` com sucesso.
- As regras dos `AGENTS.md` valem para todos os agentes. Validação que o repositório proíbe à IA vira validação manual do dev; nunca é executada nem dada como feita.
- `AGENTS.md`, aqui e nos agentes, é o guia do projeto: `AGENTS.md`, `CLAUDE.md` ou equivalente. Sem guia, levante os comandos de validação e as convenções no README, nos manifestos e no CI, mostre-os na confirmação inicial e inclua-os no arquivo de contexto.
- O hook `.claude/hooks/guard_bash.py` barra comandos dos agentes. Exceções e bloqueios do projeto ficam em `.claude/guard.json`; só o dev o altera.
- Depois da confirmação inicial, siga por todas as ondas sem pedir para continuar. Pare só nos casos de "Quando parar".

## Git

Use sempre `.claude/orchestrator/orq.sh`; não reproduza os comandos à mão.

| Comando | Uso |
|---|---|
| `preflight <workspace> <slug> <git_root>...` | Estado dos repositórios, retomada e sessões concorrentes |
| `init <slug> <git_root> <base>` | Cria ou reconecta `_integration`, na branch `orchestrator/<slug>` |
| `unit <slug> <git_root> <unidade>` | Cria o worktree e a branch `unit/<slug>/<unidade>` a partir do que já foi integrado |
| `integrate <slug> <git_root> <unidade>` | Cherry-pick na integração; em conflito, desfaz e sai com código 4 |
| `drop <slug> <git_root> <unidade>` | Remove worktree e branch; recusa se houver trabalho não integrado |
| `finish <slug> <git_root>` | Remove `_integration`; a branch `orchestrator/<slug>` é o entregável e permanece |

As dependências (`node_modules`, `vendor`) são **copiadas** para cada worktree. Não troque por symlink: alguns carregadores, como o autoload do Composer, resolvem o caminho real e usariam o código do diretório principal. Outros ambientes (`.venv`, `target`) não são copiados; se a validação precisar, prepare-os no worktree antes de disparar o worker. Arquivos `.env` não são copiados; se uma validação precisar deles, pergunte ao dev, porque podem apontar para produção.

## Estados

| Estado | Significado | Libera dependentes? |
|---|---|---|
| `pending` | Não iniciada | Não |
| `done` | Integrada e com as validações automáticas verdes | Sim |
| `manual_pending` | Integrada e verde; falta só checagem do dev | Sim, salvo se o dependente precisar do resultado dessa checagem |
| `blocked` | Falhou, conflitou ou depende de unidade bloqueada | Não |

Unidade que só o dev pode executar (rodar SQL, deploy, console externo; título com "[dev]") não vai para worker. Entregue o passo a passo, registre como ação do dev e trate os dependentes como `blocked` até ele confirmar.

## 1. Preparar

1. Leia o documento de tracking, os ADRs vigentes e os `AGENTS.md` da raiz e dos repositórios envolvidos.
2. Monte o grafo: unidade → dependências, `git_root`, critério de conclusão. Pare se houver ciclo ou unidade sem `git_root`. Unidade que cruza repositórios deve ser dividida.
3. Rode `preflight`. Escolha a base de cada repositório pela tabela de branches do `AGENTS.md` ou pelo documento; na falta deles, use a branch padrão do remoto. Não presuma `main`.
4. Mostre ao dev: ondas, base por repositório, alterações não commitadas (elas **não** entram nos worktrees), sessões ativas em repositórios em comum, o que ficará para validação manual. Peça **uma** confirmação.

Havendo checkpoint ou branch `orchestrator/<slug>`, é uma retomada: reconstrua o estado a partir do tracking e da branch, e mostre só o que falta.

## 2. Executar uma onda

1. Releia o tracking no disco. A onda é formada pelas unidades `pending` com todas as dependências liberadas.
2. Paralelize até 3 unidades (ou `--max-parallel`). Serialize as que tocam os mesmos arquivos ou mudam um contrato que a outra consome; na dúvida, serialize.
3. Grave o checkpoint com `in_progress_wave` preenchido.
4. Por unidade: `init` (uma vez por repositório), `unit` e o arquivo de contexto (abaixo).
5. Dispare um agente `orchestrator-worker` por unidade, todos na mesma mensagem, passando só caminhos absolutos: `context_file`, `report_file`, `worktree_path`, `git_root`, `branch`. Não peça isolamento de worktree à ferramenta Agent: ela partiria da branch errada.

O arquivo de contexto traz objetivo e critério de conclusão, tarefas com sua validação, restrições e ADRs aplicáveis (resumo e caminho), arquivos relevantes, comandos do repositório, `AGENTS.md` a ler e o que as dependências entregaram. O worker não deve precisar do documento inteiro.

## 3. Integrar

Uma unidade por vez, na ordem de dependência:

1. Leia o report. Sem evidência por tarefa, ou com alteração fora do escopo no `git diff --stat`, devolva ao mesmo worker via SendMessage.
2. Rode `integrate`. Em conflito (4), peça ao mesmo worker para atualizar sua branch sobre `orchestrator/<slug>`, resolver e revalidar; tente de novo uma vez.
3. Atualize o tracking e materialize os ADRs propostos, com o próximo número livre. Nos roteiros de validação manual, troque o caminho do worktree, que será removido, pela branch `orchestrator/<slug>`.
4. Rode `drop` e apague o contexto. Apague o report depois de levar a evidência ao tracking. Em unidade `blocked`, preserve tudo.

Worker que falhou recebe **uma** nova tentativa com o erro em mãos. Persistindo, marque `blocked` com a causa.

## 4. Verificar

Dispare o agente `orchestrator-verifier` sobre o `_integration` de cada repositório alterado, passando critérios de conclusão, commits da onda, validações permitidas e `AGENTS.md`.

- Até 3 unidades no total: uma vez, no final. Acima disso: a cada onda, e no final sobre o conjunto.
- Achado bloqueante: crie a unidade `<unidade>_fix1`, com o achado como contexto, e repita integração e verificação. No máximo duas correções por unidade; depois, `blocked`.
- Não corrija você mesmo na integração.

## 5. Checkpoint

`.orchestrator_checkpoint`, ao lado do documento de tracking:

```json
{
  "slug": "<slug>",
  "last_wave": 2,
  "in_progress_wave": null,
  "units": { "phase_01": "done", "phase_02": "manual_pending" },
  "bases": { "<git_root>": "<base>" }
}
```

`in_progress_wave` recebe o número da onda enquanto há workers rodando e volta a `null` ao fim dela. Apague o arquivo no encerramento, salvo se restar unidade `blocked`.

## 6. Quando parar

- **Tudo liberado:** nenhuma unidade `pending`. Verificação final, `finish` e relatório.
- **Sem elegíveis:** restam `pending`, mas todas dependem de `blocked`. Marque-as `blocked` citando a origem, mantenha os worktrees e relate como **parcial**.
- **Decisão do dev:** contradição entre tarefa, restrição e ADR, ou mudança de escopo. Termine as unidades independentes da onda e pergunte.

O relatório final diz, por unidade, o estado e a evidência; as validações manuais pendentes, com o passo a passo; as branches entregues por repositório; e os ADRs criados. Só diga "concluído" se nada estiver `blocked` e, havendo `manual_pending`, diga "implementado, com validação manual pendente".
