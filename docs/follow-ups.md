# Follow-ups

Things to do next.  Tick an item when it lands, and move anything that grows
into a project of its own into its own file.

Last reviewed: 2026-12-31.


## After the refresh (PR #58)

Left over from the toolchain, CI and Ubuntu 26.04 refresh.

- [ ] **Close the stale Dependabot PRs and branches** once the refresh is on
  `main`.  They bump Python packages that the old `requirements.txt` (since
  removed; the versions now come from `flake.lock`) had already passed
  (`cryptography` 49 and 50, `setuptools` 83, `filelock` 3.29.4 and so on), and
  there are matching `dependabot/*` branches on the remote.  Then confirm the
  50 open Dependabot alerts close (1 critical, `certifi`).  Each was checked
  against the new pins on 2026-12-31 and is patched by them, but Dependabot
  only rescans the default branch.
- [ ] **Add more linting to `make lint`.**  `lint` runs gitleaks, actionlint,
  ansible-lint, a Nix parse check, yamllint and zizmor.  Still to add:
  shellcheck, when the repo has a shell script again, and Python linting for
  `inventory/lima-inventory.py` if more Python files appear.  A Makefile lint
  (`lint-makefile`) comes with the `makefiles/` restructure.
- [ ] **Run the real playbooks once** on a freshly built VM:
  `playbook-dev-vm.yaml` and `playbook-dev-vm-home.yaml`.  Molecule runs the
  same roles (`prepare.yml` and `converge.yml`) but not the playbook files,
  their `pre_tasks`, or the private variables file, and it runs the user roles
  as root with `become_user` instead of as `ansible_user`.
- [ ] **Check `inventory/lima-inventory.py` against the newest Lima.**  It was
  fixed for the Lima 2.x output format, and only checked against older 2.x
  releases.  Local `limactl` was 2.3.0 and 2.3.2 was the latest on 2026-12-31.
  Running the script with a VM up is read-only.
- [ ] **Check the package names on other distributions.**  `qemu-user-static`
  became `qemu-user-binfmt` in `phdz_sys_linux_baseline` because on Ubuntu
  26.04 the old name is only a virtual package (qemu 9.1 merged the static
  binaries into `qemu-user`).  On Ubuntu 24.04 the new name installs the
  dynamic `qemu-user` 8.2.2 instead.  The role applies to any Debian-family
  host, so check Debian 12 and 13 if they are in scope, and use a per-release
  variable if the names differ.  `plans/rosetta-x86-64.md` still says
  `qemu-user-static`.
- [ ] **Watch the CI workflow state.**  GitHub had turned it off
  (`disabled_inactivity`, after 60 days without repository activity) and no
  push ran CI until it was re-enabled on 2026-12-31.  A merge to `main` counts
  as activity.  If the weekly cron sits idle again, a keep-alive or a note in
  the README would save the next surprise.


## Planned

- [ ] **Pin the `dotfiles-zsh` castle in Molecule.**  It is listed in
  `molecule/default/group_vars/all.yml` with no branch, so a change on `main`
  there can break this repo's CI with nothing changed here.
  Check first whether `phdz_homeshick_castles` accepts a ref.  A pin stops the
  surprise breakage, but needs a bump each time the flake changes.
- [ ] **Assert more in `molecule/default/verify.yml`.**  It only checks Nix
  (`verify/nix.yml`).  `phdz_homeshick`, `phdz_nix_home_manager`,
  `phdz_gpg_keys`, `phdz_claude_code` and `phdz_secure_home` are only known to
  run without failing.
- [ ] **Add macOS CI, using Nix.**  The old MacPorts job
  (`integration-test-macports`) was commented out in `3bc08db` (2026-02-01)
  and deleted along with MacPorts support.  Write the new job from scratch on
  a current `macos-*` runner: install Nix, enter the dev shell, and run the
  playbooks' Darwin paths.  Decide first what it should check, since
  Molecule's containers are Linux-only: most likely the `phdz_defaults`
  Darwin branches (`dscl`, `darwin.yaml`) and a converge of the roles that
  apply to macOS.
- [ ] **Role metadata.**  `phdz_gpg_keys` has `min_ansible_version: '2.14'` and
  `phdz_homeshick` has `"2.12"`, and neither matches what is tested now
  (ansible-core 2.22).  Only matters if the Galaxy metadata does.


## Loose ends

- [ ] Add `help` and `all` to `all_phony_targets` in the `Makefile`.  Harmless unless a file with one of those names appears.
- [ ] The `remote_tmp ... did not exist and was created with a mode of 0700`
  warning in `phdz_claude_code`.  The first task run as `tester` creates
  `~/.ansible/tmp`.  Setting `remote_tmp` would silence it, but check the
  interaction with `become_user` and Nix first.
- [ ] Upstream warnings to re-check after ansible-core 2.23: the `oneline` and
  `tree` callback deprecations (printed by ansible-core itself, not from this
  repo), and the `cryptography` DSA warning from `ansible/_internal/_ssh`.
  Nothing to do here until then.
- [ ] `molecule` and `ansible-lint` print 94 `WARNING  Another version of
  '<collection>' ... was found installed` lines per run, one per collection in
  the `ansible` package.  Harmless: the same version is listed twice, from the
  merged Nix Python environment (`python3-3.14.11-env/.../site-packages`,
  symlinks) and from the real `python3.14-ansible-14.6.0/.../site-packages`
  that ansible-core's wrapper also puts on `sys.path`.  `ansible-compat`
  (`runtime.py`, `_parse_galaxy_collection_list`) compares the paths as text
  and does not see that they resolve to the same directory.  Left alone on
  purpose.  To fix: patch `ansible-compat` to skip a repeat when both paths
  resolve to the same real path, carry it as an overlay in `nix/overlays/`,
  and report it upstream.  Avoid setting `ANSIBLE_COLLECTIONS_SCAN_SYS_PATH`:
  `molecule/default/molecule.yml` sets its own `ANSIBLE_COLLECTIONS_PATH`, and
  that could hide `ansible.posix` from converge.  Clearing `PYTHONPATH` in the
  dev shell quiets `ansible-lint` only.
- [ ] The Molecule scenario has no `side_effect.yml` or `cleanup.yml`, so every
  run prints three "Missing playbook" warnings.  Left alone on purpose: see
  Decisions.


## Decisions

Settled during the refresh, so they do not get re-argued.

- **No explicit `test_sequence` in Molecule.**  It would silence the "Missing
  playbook" warnings, but a hand-written sequence also skips any
  `cleanup.yml` or `side_effect.yml` added later, and any step Molecule adds to
  its defaults, with no sign it happened.  The warnings are the safety net.
- **The Nix installer stays unpinned.**  `phdz_sys_nix` uses
  `https://nixos.org/nix/install`, which follows upstream (2.36.1 on
  2026-12-31).  It only installs when `/nix/var/nix/profiles/default/bin/nix`
  is missing, so existing hosts are never upgraded by the role.
- **`phdz_nix_home_manager_version` follows the flake.**  It is `release-26.11`
  and should move with the `nixpkgs` and `home-manager` pins in
  `dotfiles-zsh` (`home/.config/home-manager/flake.nix`).  `home.stateVersion`
  there is not a channel pin and does not move with them.


## Ideas

- **Pin the Nix installer to a release** (for example
  `https://releases.nixos.org/nix/nix-2.36.1/install`) if reproducible installs
  ever matter more than staying current.
- **Upgrade Nix on existing hosts** in the role, for example with
  `nix upgrade-nix`, if hosts stop being rebuilt from scratch.


## External dependencies

Waiting on something outside this repo.  Remove the item when the work lands.

- [ ] **Drop the `molecule-plugins` override** in
  `nix/overlays/molecule-plugins.nix` once the locked nixpkgs has
  `molecule-plugins` 26.11.0 or newer.  nixpkgs `nixos-26.11` ships 25.8.12.
  The update PR is [NixOS/nixpkgs#540003](https://github.com/NixOS/nixpkgs/pull/540003)
  (open since 2026-07-09, passed `nixpkgs-review`, not merged; the package has
  no maintainer).  Check it when bumping `flake.lock` or moving to the next
  nixpkgs release.  Then delete the file and its line in `flake.nix`.
