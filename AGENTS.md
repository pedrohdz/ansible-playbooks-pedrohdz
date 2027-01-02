# AGENTS.md — AI Instructions

Instructions for AI coding agents and any automated system that edits,
reviews, or generates code in this repository.  If anything here conflicts
with other repo docs, follow this file.  If still in doubt, ask.

## Conventions

- Follow all rules in `CONVENTIONS.md`.  It is the authoritative source for
  naming, idempotency, task and handler patterns, tags, and YAML style.
- Do not restate or reinterpret those rules here.
- If a change would violate `CONVENTIONS.md`, say so plainly and ask before
  proceeding.

## Scope

- Only modify code that is part of the requested change.
  - Do not clean up, reformat, rename, or refactor adjacent code.
  - If a related change seems necessary, ask first.
- Never revert previous changes unless explicitly told to.
- Ask before:
  - changing shared defaults in `roles/phdz_defaults/`,
  - changing public variables, facts, or role behavior,
  - changing CI or GitHub Actions workflow definitions,
  - upgrading or changing dependencies.
- Prefer idiomatic constructs for the language or tool (standard Ansible
  modules and patterns, POSIX shell, standard YAML).

## After editing

- Summarize what changed and why, referencing the files touched.
- Call out any impact on Molecule or CI behavior.
- If tests were not run, say which command would validate the change.

## Reviews

When reviewing a PR or a set of changes:

- Briefly describe the functional change you believe it introduces.
- Give a **numbered** list of recommended changes, highest priority first,
  with sub-bullets only to clarify an item.
- Flag security-related issues with an explicit `SECURITY:` label and a brief
  explanation of the risk.  Security-relevant areas include:
  - use of `shell` or `command`
  - credential or secret handling
  - file permissions and ownership
  - network access or downloads
  - privilege escalation (`become`)
- Prefer conservative guidance: when in doubt, flag and ask.

A review is successful when it verifies correctness and idempotency, security
and safety, and conformance with `CONVENTIONS.md` and repository patterns.
