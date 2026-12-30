#!/usr/bin/env bash
# Operações Git do motor de orquestração. Nunca faz checkout no diretório principal nem push.
set -euo pipefail

usage() {
  cat <<'U'
orq.sh preflight <workspace> <slug> <git_root>...   estado dos repositórios e sessões concorrentes
orq.sh init      <slug> <git_root> <base>           cria ou reconecta o worktree de integração
orq.sh unit      <slug> <git_root> <unidade>        cria o worktree da unidade (phase_NN, task_NN, ..._fix1)
orq.sh integrate <slug> <git_root> <unidade>        cherry-pick da unidade na integração
orq.sh drop      <slug> <git_root> <unidade>        remove worktree e branch já integrados
orq.sh finish    <slug> <git_root>                  remove o worktree de integração (a branch fica)
Saída: 0 ok · 2 uso · 3 pré-condição · 4 conflito · 5 sem commit · 6 trabalho não integrado
U
  exit 2
}

die() { local code=$1; shift; echo "ERRO: $*" >&2; exit "$code"; }

check_name() {
  case "$1" in ''|.*|*[!A-Za-z0-9._-]*) die 2 "nome inválido: '$1'";; esac
}

load() { # slug git_root
  check_name "$1"
  SLUG=$1
  ROOT=$(git -C "$2" rev-parse --show-toplevel 2>/dev/null) || die 3 "não é repositório Git: $2"
  WT_DIR="$ROOT/.worktrees/$SLUG"
  INTEG="$WT_DIR/_integration"
  ORCH="orchestrator/$SLUG"
}

has_branch() { git -C "$ROOT" show-ref --verify --quiet "refs/heads/$1"; }

exclude_worktrees() {
  git -C "$ROOT" check-ignore -q .worktrees/x && return 0
  local file
  file=$(git -C "$ROOT" rev-parse --path-format=absolute --git-path info/exclude)
  mkdir -p "$(dirname "$file")"
  printf '\n/.worktrees/\n' >> "$file"
}

clone_dir() { # cópia por clone do sistema de arquivos quando houver suporte
  cp -Rc "$1" "$2" 2>/dev/null && return 0
  rm -rf "$2"
  cp -R --reflink=auto "$1" "$2" 2>/dev/null && return 0
  rm -rf "$2"
  cp -R "$1" "$2"
}

# Cópia, nunca symlink: o autoload do Composer resolve __DIR__ pelo caminho real e,
# com symlink, carrega o código do diretório principal em vez do worktree.
copy_deps() { # destino
  local src rel
  find "$ROOT" \( -name .git -o -name .worktrees -o -name .claude \) -prune -o \
    -type d \( -name node_modules -o -name vendor \) -prune -print | while IFS= read -r src; do
    rel=${src#"$ROOT"/}
    [ -e "$1/$rel" ] && continue
    if ! git -C "$ROOT" check-ignore -q "$rel"; then
      echo "AVISO: $rel não é versionado nem ignorado; não copiado" >&2
      continue
    fi
    mkdir -p "$(dirname "$1/$rel")"
    clone_dir "$src" "$1/$rel"
    echo "deps: $rel"
  done
}

require_integration() {
  [ -d "$INTEG" ] || die 3 "worktree de integração ausente; rode init"
  local head
  head=$(git -C "$INTEG" symbolic-ref --short -q HEAD || true)
  [ "$head" = "$ORCH" ] || die 3 "_integration está em '${head:-HEAD solto}', esperado $ORCH"
  [ -z "$(git -C "$INTEG" status --porcelain)" ] || die 3 "_integration tem alterações pendentes"
}

pending_commits() { # branch da unidade
  git -C "$ROOT" rev-list --reverse --no-merges --cherry-pick --right-only "$ORCH...$1"
}

cmd_preflight() {
  [ $# -ge 3 ] || usage
  local ws=$1 slug=$2 cp dirty root
  shift 2
  for root in "$@"; do
    load "$slug" "$root"
    dirty=$(git -C "$ROOT" status --porcelain | wc -l | tr -d ' ')
    echo "repo=$ROOT branch=$(git -C "$ROOT" branch --show-current) nao_commitados=$dirty"
    [ "$dirty" = 0 ] || echo "  AVISO: alterações não commitadas não entram nos worktrees"
    has_branch "$ORCH" && echo "  retomada: $ORCH já existe em $(git -C "$ROOT" rev-parse --short "$ORCH")"
    git -C "$ROOT" worktree list --porcelain | sed -n 's/^worktree /  worktree: /p' | tail -n +2
  done
  for cp in "$ws"/.plans/*/.orchestrator_checkpoint "$ws"/.specs/*/.orchestrator_checkpoint; do
    [ -e "$cp" ] || continue
    [ "$(basename "$(dirname "$cp")")" = "$slug" ] && continue
    # null ou ausente = nenhuma onda em andamento
    grep -Eq '"in_progress_wave"[[:space:]]*:[[:space:]]*[0-9]' "$cp" && echo "SESSAO_ATIVA: $cp"
  done
  return 0
}

cmd_init() {
  [ $# -eq 3 ] || usage
  load "$1" "$2"
  exclude_worktrees
  mkdir -p "$WT_DIR"
  git -C "$ROOT" worktree prune
  if [ ! -d "$INTEG" ]; then
    if has_branch "$ORCH"; then
      git -C "$ROOT" worktree add -q "$INTEG" "$ORCH"
    else
      git -C "$ROOT" rev-parse --verify --quiet "$3^{commit}" >/dev/null || die 3 "base inexistente: $3"
      git -C "$ROOT" worktree add -q --no-track -b "$ORCH" "$INTEG" "$3"
    fi
  fi
  require_integration
  copy_deps "$INTEG"
  echo "integration=$INTEG head=$(git -C "$INTEG" rev-parse --short HEAD)"
}

cmd_unit() {
  [ $# -eq 3 ] || usage
  load "$1" "$2"
  check_name "$3"
  require_integration
  local wt="$WT_DIR/$3" br="unit/$SLUG/$3"
  if [ ! -d "$wt" ]; then
    if has_branch "$br"; then
      git -C "$ROOT" worktree add -q "$wt" "$br"
    else
      git -C "$ROOT" worktree add -q -b "$br" "$wt" "$ORCH"
      git -C "$ROOT" config "branch.$br.orqbase" "$(git -C "$ROOT" rev-parse "$br")"
    fi
  fi
  copy_deps "$wt"
  echo "worktree=$wt branch=$br base=$(git -C "$ROOT" merge-base "$ORCH" "$br")"
}

cmd_integrate() {
  [ $# -eq 3 ] || usage
  load "$1" "$2"
  check_name "$3"
  require_integration
  local wt="$WT_DIR/$3" br="unit/$SLUG/$3" commits
  has_branch "$br" || die 3 "branch inexistente: $br"
  if [ -d "$wt" ] && [ -n "$(git -C "$wt" status --porcelain)" ]; then
    die 3 "$3 tem alterações não commitadas"
  fi
  commits=$(pending_commits "$br")
  if [ -z "$commits" ]; then
    # após fast-forward a branch não tem commit à frente; a base gravada distingue "já integrada" de "nada feito"
    if [ "$(git -C "$ROOT" rev-parse "$br")" != "$(git -C "$ROOT" config "branch.$br.orqbase" || true)" ]; then
      echo "já integrada: $3"
      return 0
    fi
    die 5 "$3 não tem commit para integrar"
  fi
  # shellcheck disable=SC2086
  if ! git -C "$INTEG" cherry-pick $commits >/dev/null 2>&1; then
    git -C "$INTEG" diff --name-only --diff-filter=U | sed 's/^/conflito: /' >&2
    git -C "$INTEG" cherry-pick --abort
    die 4 "conflito ao integrar $3; integração restaurada"
  fi
  echo "integrada=$3 head=$(git -C "$INTEG" rev-parse --short HEAD) commits=$(echo "$commits" | wc -l | tr -d ' ')"
}

cmd_drop() {
  [ $# -eq 3 ] || usage
  load "$1" "$2"
  check_name "$3"
  local wt="$WT_DIR/$3" br="unit/$SLUG/$3"
  [ "$3" != _integration ] || die 2 "use finish para o worktree de integração"
  has_branch "$br" || die 3 "branch inexistente: $br"
  [ -z "$(pending_commits "$br")" ] || die 6 "$3 tem commits não integrados; nada foi removido"
  # sem --force: o Git recusa se houver alteração não commitada
  if [ -d "$wt" ]; then git -C "$ROOT" worktree remove "$wt" || die 6 "worktree de $3 preservado"; fi
  git -C "$ROOT" branch -q -D "$br"
  echo "removida=$3"
}

cmd_finish() {
  [ $# -eq 2 ] || usage
  load "$1" "$2"
  local left
  left=$(git -C "$ROOT" for-each-ref --format='%(refname:short)' "refs/heads/unit/$SLUG/")
  [ -z "$left" ] || die 6 "unidades ainda abertas: $(echo $left)"
  if [ -d "$INTEG" ]; then git -C "$ROOT" worktree remove "$INTEG" || die 6 "_integration preservado"; fi
  rmdir "$WT_DIR" 2>/dev/null || true
  echo "entregavel=$ORCH head=$(git -C "$ROOT" rev-parse --short "$ORCH")"
}

[ $# -ge 1 ] || usage
cmd=$1; shift
case "$cmd" in
  preflight|init|unit|integrate|drop|finish) "cmd_$cmd" "$@" ;;
  *) usage ;;
esac
