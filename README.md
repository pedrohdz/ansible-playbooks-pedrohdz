# ansible-playbooks-pedrohdz

These are my _Ansible_ playbooks for setting up my development workstations,
and more.

## Quick start

This section is meant to help you get up and running quickly — from environment
setup to running the main playbooks.

> **Warning:**  
> The file `~/.private/ansible/dev-workstation/vars/baseline.yaml` **must
> exist** before running the playbooks.  
> Use [molecule/default/group_vars/all.yml](molecule/default/group_vars/all.yml)
> as an example to create and structure this file.

```shell
# Enter the dev shell: Ansible, Molecule and the linters, pinned by
# flake.lock.  To keep your own shell: nix develop --command zsh
nix develop

ansible-inventory --graph

ansible-playbook --limit lima-dev-vm playbook-dev-vm.yaml

ansible-playbook --limit lima-dev-vm playbook-dev-vm-home.yaml
```

## Overview

This repository defines reproducible workstation setup through modular Ansible
playbooks and roles, tested locally via Molecule and continuously in GitHub
Actions.

**Ansible Playbooks**

- `playbook-dev-vm.yaml`: performs system‑level setup (requires sudo).
- `playbook-dev-vm-home.yaml`: applies per‑user configuration (non‑sudo).

**Top‑level files**

- `flake.nix` and `flake.lock`: the dev shell (Ansible, Molecule, linters) and
  its pinned versions.  `nix/overlays/` holds overrides of nixpkgs packages.
- `Makefile`: main entry point for linting and testing.

**Roles**

- `roles/phdz_sys_linux_baseline`: base package and service setup.
- `roles/phdz_sys_nix`: installs/configures Nix daemon.
- `roles/phdz_sys_dev_user`: creates the dev user and sudo privileges.
- `roles/phdz_ssh_keys` / `roles/phdz_gpg_keys`: manage SSH and GPG keys.
- `roles/phdz_homeshick`: clones dotfile repositories (“castles”).
- `roles/phdz_nix_home_manager`: applies Nix Home‑Manager configuration.
- `roles/phdz_secure_home`: secures home directory permissions.

**Testing and CI**

- `molecule/`: Molecule scenario definitions for verification.
- `.github/workflows/`: GitHub Actions running linting and Molecule tests.

## Development

### Quick Start

This section helps contributors set up a local development and testing
environment.

```shell
# Enter the dev shell.  Needed for every make target except `make help`.
# To keep your own shell: nix develop --command zsh
nix develop

# Lint, then run the molecule tests (what CI runs)
make ci

# Lint only
make lint
```

With [direnv](https://direnv.net/) (and, for speed,
[nix-direnv](https://github.com/nix-community/nix-direnv)) you do not need
`nix develop`: the committed `.envrc` loads the dev shell when you enter the
directory, and each worktree gets its own.  Run `direnv allow` once in each
new worktree.  The `.envrc` asks for approval again whenever `flake.nix`,
`flake.lock`, `scripts/shell-env.sh` or a file in `nix/overlays/` changes, for
example after you pull a branch that touches them: read the diff, then run
`direnv allow`.  It needs a direnv with `require_allowed` (2.38.2 has it); on an
older one the shell does not load.

Entering the dev shell also registers a git `pre-commit` hook (git 2.54 or
newer) that runs `make pre-commit`, the fast lints, in its own dev shell.  The
setting lives in the shared git config, so it covers every worktree.  Skip it
for one commit with `git commit --no-verify`; CI still runs everything.

Example Molecule commands:

```shell
# Create a test container
molecule create

# Shell into the test container
molecule shell

# Converge only (apply without destroy)
molecule converge

# Run full test cycle (destroys current and new containers)
molecule test

# Verify after converge
molecule verify

# Cleanup instances
molecule destroy
```

### Update the tools

The tool versions are pinned in `flake.lock`.  To update them:

```shell
nix flake update
```

## Resources

- [LICENSE](LICENSE)
- [Development Conventions](CONVENTIONS.md)
- [Follow-ups](docs/follow-ups.md): planned work and ideas
