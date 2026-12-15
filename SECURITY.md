# SECURITY.md — my-mimocode-setup

## What this repository is

A **public**, Unlicensed portable setup for MiMo Code agents: skills, a
config template, a git `commit-msg` hook, and global process rules.
It contains **no credentials**.

## Secrets inventory

| Item | In this repo? | Notes |
|------|---------------|-------|
| API keys / tokens (`auth.json`, `mimo-key-name`) | **No** | Never published; stay on the device |
| Session database `mimocode.db` | **No** | Private conversation/state |
| Agent memory under `…/mimocode/memory/` | **No** | May hold personal/project notes |
| Plans under `.mimocode/plans/` | **No** | Project-local |
| Skill text (`elementary-coder`, `plan-review-gate`) | Yes | Process rules only |
| Config template (`config/mimocode.jsonc`) | Yes | Model names and paths; no secrets |
| Commit hook (`hooks/commit-msg`) | Yes | Message-only gate; no secrets |
| Global process rules (`rules/GLOBAL-RULES.md`) | Yes | No personal project memory |

## Threat model (short)

- **Assume the repo is world-readable.** Anything committed can be forked,
  scraped, or mirrored forever.
- **Do not add** session logs, memory dumps, `.env`, key files, or
  screenshots of tokens — even “just for backup.”
- **Install path risk:** `install.sh` writes under `~/.config/mimocode`
  and `~/.config/git/hooks`. It must not run unattended on a machine you
  do not control; conflict checks exist so a foreign `commit-msg` is not
  silently replaced.
- **Hook bypass:** humans can unset `MIMOCODE` / `MIMOCODE_RUN_ID` or use
  `git commit --no-verify`. The hook is a guardrail for agents, not an
  anti-tamper system.
- **Supply chain:** when updating this repo on a new device, review the
  diff (`git log -p`) before `install.sh --install`. Prefer your own fork
  if you need review control.

## What this design does not protect against

- A malicious change pushed to a fork you then install without reading
- Local malware that already reads `~/.config`
- Leaks from *other* tools that share this machine

## Reporting

If you find a secret or personal data in this repository, open a private
contact with the maintainer (GitHub security advisory on the repo if
enabled) — do not file a public issue with the secret value.
