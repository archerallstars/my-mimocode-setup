# TESTING.md — my-mimocode-setup

Living outline of what has been **live-verified** on a real machine.
Unit-style shell checks are a gate; they are not a substitute for an
install on a fresh device.

## Gates

- [x] `install.sh --check` runs and exits 0 on the source machine when
      skills, config (modulo `skills.paths`), hook, and `core.hooksPath`
      already match
- [x] `install.sh --check` exits 2 and prints `CONFLICT:` lines when a
      target file differs (verified by temporary edit + restore)
- [x] No secrets in tracked files (`auth.json`, keys, memory, db not in
      repo; grep for `API_KEY`/`token=` patterns is clean)

## Live-verify

- [x] Source machine: `--check` reports NO CONFLICTS (this snapshot
      matches the live install)
- [ ] Fresh clone + `--install` on a second machine (clean HOME)
- [ ] Conflict path: existing different `mimocode.jsonc` → `--install`
      aborts with exit 2 and does not overwrite
- [ ] After install: MiMo Code lists skills `elementary-coder` and
      `plan-review-gate`
- [ ] After install: agent commit without provenance block is rejected by
      `hooks/commit-msg`
- [ ] After install: pressing `ctrl+c` while typing in the TUI prompt input
      box does not clear non-empty input (`keybinds.input_clear: "none"`), but
      pressing `ctrl+c` on an empty input box still triggers `app_exit` as
      expected

## Not features

- Live sync of `~/.local/share/mimocode/` (memory, logs, DB) — out of scope
- Automatic pull/update daemon
- Windows installer (script is POSIX shell)
