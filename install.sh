#!/usr/bin/env bash
# install.sh — install my-mimocode-setup onto this machine.
#
# Conflict-first: --check is read-only. --install refuses to overwrite
# anything that differs from the repo until the user has chosen.
#
# Exit codes:
#   0  clean / success
#   2  conflicts found (ask the user; do not guess)

set -eu

REPO_ROOT="$(cd "$(dirname "$0")" && pwd)"
MODE="${1:---check}"

SKILLS_DIR="${MIMOCODE_SKILLS_DIR:-$HOME/.config/mimocode/skills}"
CONFIG_DIR="${MIMOCODE_CONFIG_DIR:-$HOME/.config/mimocode}"
CONFIG_FILE="$CONFIG_DIR/mimocode.jsonc"
HOOKS_DIR="${MIMOCODE_HOOKS_DIR:-$HOME/.config/git/hooks}"
MEMORY_GLOBAL="${MIMOCODE_MEMORY_GLOBAL:-$HOME/.local/share/mimocode/memory/global/MEMORY.md}"

conflicts=0
report() { printf '%s\n' "$*"; }
conflict() { conflicts=$((conflicts + 1)); report "CONFLICT: $*"; }

same_file() {
  # identical content?
  cmp -s "$1" "$2"
}

# --- paths this install would create ---
install_skill() {
  local name="$1"
  local src="$REPO_ROOT/skills/$name/SKILL.md"
  local dst="$SKILLS_DIR/$name/SKILL.md"

  if [ ! -f "$src" ]; then
    conflict "repo skill missing: $src"
    return
  fi
  if [ ! -e "$dst" ]; then
    report "OK missing (will install): $dst"
    return
  fi
  if same_file "$src" "$dst"; then
    report "OK same: $dst"
    return
  fi
  conflict "skill differs: $dst"
  report "  repo: $src"
  report "  local: $dst"
}

install_hooks() {
  local src="$REPO_ROOT/hooks/commit-msg"
  local dst="$HOOKS_DIR/commit-msg"

  if [ ! -f "$src" ]; then
    conflict "repo hook missing: $src"
    return
  fi
  if [ ! -e "$dst" ]; then
    report "OK missing (will install): $dst"
    return
  fi
  if same_file "$src" "$dst"; then
    report "OK same: $dst"
    return
  fi
  conflict "hook differs: $dst"
  report "  repo: $src"
  report "  local: $dst"
}

install_config() {
  local src="$REPO_ROOT/config/mimocode.jsonc"
  local dst="$CONFIG_FILE"

  if [ ! -f "$src" ]; then
    conflict "repo config missing: $src"
    return
  fi
  if [ ! -e "$dst" ]; then
    report "OK missing (will install): $dst"
    return
  fi
  # Compare after substituting the skills path so machines with different
  # home dirs are not false conflicts.
  local tmp
  tmp="$(mktemp)"
  sed "s|__SKILLS_DIR__|$SKILLS_DIR|g" "$src" >"$tmp"
  if same_file "$tmp" "$dst"; then
    rm -f "$tmp"
    report "OK same (modulo skills path): $dst"
    return
  fi
  rm -f "$tmp"
  conflict "config differs: $dst"
  report "  repo template: $src"
  report "  local: $dst"
  report "  (skills.paths is substituted to $SKILLS_DIR on install)"
}

check_hooks_path() {
  local current
  current="$(git config --global --get core.hooksPath || true)"
  if [ -z "$current" ]; then
    report "OK unset core.hooksPath (will set to $HOOKS_DIR)"
    return
  fi
  # Normalize trailing slash for comparison
  local cur_n="${current%/}"
  local want_n="${HOOKS_DIR%/}"
  if [ "$cur_n" = "$want_n" ]; then
    report "OK core.hooksPath already $current"
    return
  fi
  if [ -f "$current/commit-msg" ] && same_file "$REPO_ROOT/hooks/commit-msg" "$current/commit-msg"; then
    report "NOTE core.hooksPath=$current already has the same commit-msg hook"
    return
  fi
  conflict "core.hooksPath is $current (this setup wants $HOOKS_DIR)"
}

check_memory() {
  if [ ! -f "$MEMORY_GLOBAL" ]; then
    report "OK missing (will note): $MEMORY_GLOBAL"
    return
  fi
  if grep -q 'plan-document reviewer before treating any plan as final' "$MEMORY_GLOBAL"; then
    report "OK global memory already has plan-review-gate rule"
  else
    report "NOTE global memory missing plan-review-gate rule (manual or --install --update-memory)"
  fi
}

backup_if_exists() {
  local f="$1"
  if [ -e "$f" ]; then
    local bak="$f.bak.$(date +%Y%m%d%H%M%S)"
    cp -a "$f" "$bak"
    report "backed up: $f -> $bak"
  fi
}

do_install() {
  report "== my-mimocode-setup install (conflict check first) =="
  report ""
  if ! run_check; then
    report ""
    report "ABORT install: $conflicts conflict(s). Ask the user before overwriting."
    exit 2
  fi

  mkdir -p "$SKILLS_DIR/elementary-coder" "$SKILLS_DIR/plan-review-gate" "$HOOKS_DIR" "$CONFIG_DIR"

  cp "$REPO_ROOT/skills/elementary-coder/SKILL.md" "$SKILLS_DIR/elementary-coder/SKILL.md"
  cp "$REPO_ROOT/skills/plan-review-gate/SKILL.md" "$SKILLS_DIR/plan-review-gate/SKILL.md"
  report "installed skills -> $SKILLS_DIR"

  cp "$REPO_ROOT/hooks/commit-msg" "$HOOKS_DIR/commit-msg"
  chmod +x "$HOOKS_DIR/commit-msg"
  report "installed hook -> $HOOKS_DIR/commit-msg"

  local cfg_tmp
  cfg_tmp="$(mktemp)"
  sed "s|__SKILLS_DIR__|$SKILLS_DIR|g" "$REPO_ROOT/config/mimocode.jsonc" >"$cfg_tmp"
  if [ -e "$CONFIG_FILE" ]; then
    backup_if_exists "$CONFIG_FILE"
  fi
  cp "$cfg_tmp" "$CONFIG_FILE"
  rm -f "$cfg_tmp"
  report "installed config -> $CONFIG_FILE"

  if [ -z "$(git config --global --get core.hooksPath || true)" ]; then
    git config --global core.hooksPath "$HOOKS_DIR"
    report "set core.hooksPath=$HOOKS_DIR"
  fi

  if [ "${UPDATE_MEMORY:-0}" = "1" ]; then
    if [ -f "$MEMORY_GLOBAL" ] && ! grep -q 'plan-document reviewer before treating any plan as final' "$MEMORY_GLOBAL"; then
      printf '\n%s\n' '- **Always run a plan-document reviewer before treating any plan as final.** See `plan-review-gate` skill (my-mimocode-setup).' >>"$MEMORY_GLOBAL"
      report "appended plan-review-gate pointer to $MEMORY_GLOBAL"
    fi
  else
    report "NOTE: copy rules/GLOBAL-RULES.md into agent global memory yourself, or re-run with UPDATE_MEMORY=1"
  fi

  report "DONE. Open MiMo Code and confirm skills: elementary-coder, plan-review-gate."
  exit 0
}

# prints findings, returns 0 if clean, 1 if conflicts (does not exit)
run_check() {
  conflicts=0
  install_skill elementary-coder
  install_skill plan-review-gate
  install_hooks
  install_config
  check_hooks_path
  check_memory
  [ "$conflicts" -eq 0 ]
}

do_check() {
  report "== my-mimocode-setup conflict check =="
  report "skills dir: $SKILLS_DIR"
  report "config:     $CONFIG_FILE"
  report "hooks dir:  $HOOKS_DIR"
  report "memory:     $MEMORY_GLOBAL"
  report ""
  if run_check; then
    report ""
    report "RESULT: NO CONFLICTS."
    exit 0
  fi
  report ""
  report "RESULT: $conflicts CONFLICT(S)."
  report "Ask the user: keep-local / take-repo / skip for each file."
  report "Nothing was written by this check."
  exit 2
}

case "$MODE" in
  --check | check)
    do_check
    ;;
  --install | install)
    do_install
    ;;
  *)
    echo "usage: $0 --check | --install" >&2
    exit 1
    ;;
esac
