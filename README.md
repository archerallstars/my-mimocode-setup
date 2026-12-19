# my-mimocode-setup

Portable MiMo Code agent setup: skills, config template, commit-provenance
hook, and global agent rules. Use it so every device where MiMo Code runs
follows the same working habits.

**License:** Unlicense (public domain). Anyone may use, modify, and
redistribute for any purpose.

## What is in this repo

| Path | Installs to | Purpose |
|------|-------------|---------|
| `skills/elementary-coder/` | `~/.config/mimocode/skills/elementary-coder/` | Readable code standard + commit provenance (rule 24) |
| `skills/plan-review-gate/` | `~/.config/mimocode/skills/plan-review-gate/` | Mandatory plan-document reviewer before a plan is final |
| `config/mimocode.jsonc` | `~/.config/mimocode/mimocode.jsonc` | Model/agent defaults (plan vs build), skill path, `plan_exit: false`, `keybinds` (`input_clear: "none"` to stop `ctrl+c` from wiping typed input) |
| `hooks/commit-msg` | git `core.hooksPath` → `commit-msg` | Rejects agent commits missing the provenance block |
| `rules/GLOBAL-RULES.md` | agent memory (see below) | Process rules every agent on this setup should follow |

Note: MiMoCode v0.1.18+ migrates `keybinds` from `mimocode.jsonc` into `~/.config/mimocode/tui.json` on the first TUI launch if `tui.json` does not exist yet (backing up `mimocode.jsonc` to `mimocode.jsonc.tui-migration.bak`); if `tui.json` already exists, migration is skipped and `keybinds` remains in `mimocode.jsonc`.

**Not in this repo (never publish these):**

- `auth.json`, API keys, `mimo-key-name`
- Session database `mimocode.db`
- Project/session memory under `~/.local/share/mimocode/memory/`
- Plans under `.mimocode/plans/`
- Machine-specific plugins (herdr, etc.) unless you sanitize paths first

## Install on a new device

**Agents: read this section before changing anything.**

1. Clone this repo.
2. Run the conflict check **first** (read-only):

   ```bash
   ./install.sh --check
   ```

3. If `--check` reports **NO CONFLICTS**, install:

   ```bash
   ./install.sh --install
   ```

4. If `--check` reports **CONFLICTS**, do **not** overwrite.
   List each conflict for the user and **ask what to do** (keep local,
   take repo, merge, or skip). Only proceed after they choose.
   Recommended options to offer:
   - **keep-local** — leave the existing file; record a note that the
     device diverges from this repo
   - **take-repo** — back up the existing file to
     `*.bak.<timestamp>` then copy from the repo
   - **skip** — do not install that file

5. After install: ensure `git config --global core.hooksPath` points at
   the directory that now holds `commit-msg` (the installer sets this
   only when you ask via `--install` and hooks are free).

6. Copy `rules/GLOBAL-RULES.md` into agent global memory
   (`…/mimocode/memory/global/MEMORY.md` `## Rules`, or point the agent
   at this file). Do not paste session notes or personal project memory
   from another machine.

## Conflict policy (summary)

| Situation | Action |
|-----------|--------|
| Target file missing | Install from repo |
| Target exists, same content | No-op (idempotent) |
| Target exists, different content | **Stop. Report. Ask user.** |
| `git config core.hooksPath` already set elsewhere | **Stop. Report. Ask user.** |
| Skills directory already has a different `elementary-coder` or `plan-review-gate` | **Stop. Report. Ask user.** |

`install.sh` exits:

- `0` — check clean or install succeeded
- `2` — conflicts found (nothing written in `--check`; nothing overwritten
  in `--install` until the user has chosen)

## After install on a new device

1. Open MiMo Code and confirm skills appear (`elementary-coder`,
   `plan-review-gate`).
2. Verify the hook: `git config --global --get core.hooksPath`.
3. Ask the agent to load `plan-review-gate` once so the rule is active.
4. Set your own models in `mimocode.jsonc` if the defaults do not match
   your subscription (defaults are `xiaomi/mimo-v2.6-flash` /
   `xiaomi/mimo-v2.6-pro`).

## Updating this repo

From the machine that owns the setup:

```bash
# after changing skills/config/hooks/rules
git add -A && git commit
git push
```

Other devices pull and re-run `./install.sh --check` then `--install`.

## Source of truth

This repo is a **snapshot of portable setup**, not a live sync of
`~/.local/share/mimocode/` (memory, logs, databases). When you change a
skill or rule on one machine, commit it here so the next device gets it.

## Security

See [SECURITY.md](SECURITY.md) — this repo is public and must never contain secrets or session memory.
