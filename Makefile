#------------------------------------------------------------------------------
# Validate
#------------------------------------------------------------------------------
# Everything except `help` must run inside this repo's dev shell.
ifneq ($(filter-out help,$(or $(MAKECMDGOALS),all)),)
  ifndef ANSIBLE_PLAYBOOKS_PEDROHDZ_SHELL
    $(error Not in the dev shell for this repo.  Run: nix develop)
  endif
endif


MOLECULE_SCENARIO   ?= default

# The lint-* leaves, split by cost.  pre-commit runs the fast ones (safe for a
# git hook); lint runs both.  lint-gitleaks goes first and .WAIT keeps the rest
# back under -j, because prerequisites alone do not order a parallel run.  Put
# a new linter in one of the two lists.
FAST_LINTS := \
    lint-gitleaks \
    .WAIT \
    lint-actionlint \
    lint-nix \
    lint-shellcheck \
    lint-yaml \
    lint-zizmor
SLOW_LINTS := \
    lint-ansible

# The commit range the history scan covers; empty means all of it.  CI sets
# it on a pull request (for example origin/main..HEAD).  Exported, so the
# recipe reads it from the environment and needs no quoting.
export GITLEAKS_LOG_OPTS ?=
GITLEAKS_CMD := gitleaks --no-banner --verbose git

# Shell files shellcheck reads: an sh or bash shebang, or a `# shellcheck
# shell=` directive (sourced files have no shebang).  Not Markdown (code
# samples).  Lazy, so `help` does not run git.
SHELL_SCRIPTS = $(sort $(patsubst ./%,%,$(shell git grep --untracked \
                  --files-with-matches -E \
                  '^([#]! ?/(usr/bin/env |bin/)(ba)?sh|[#] shellcheck shell=(ba)?sh)' \
                  -- ':!*.md')))

# The Nix files that lint-nix parses.
NIX_FILES := flake.nix $(sort $(wildcard nix/overlays/*.nix))

define SECTION

:: ============================================================================
:: Processing: $@
:: ============================================================================
endef

simple_molecule_targets := \
	molecule-converge \
	molecule-test

all_phony_targets := \
	$(simple_molecule_targets) \
	ci \
	clean \
	lint \
	lint-actionlint \
	lint-ansible \
	lint-gitleaks \
	lint-gitleaks-unredacted \
	lint-nix \
	lint-shellcheck \
	lint-yaml \
	lint-zizmor \
	molecule-destroy \
	pre-commit

.PHONY: $(all_phony_targets)


#------------------------------------------------------------------------------
# Targets
#------------------------------------------------------------------------------
all: pre-commit

## pre-commit: The fast checks, safe to run from a git hook
##  Every lint-* check except the slow ones (see SLOW_LINTS).
.PHONY: pre-commit
pre-commit: $(FAST_LINTS)

# Everything CI runs: lint first, then the Molecule tests.
ci: lint .WAIT molecule-test

$(simple_molecule_targets):
	@echo MOLECULE_SCENARIO='$(MOLECULE_SCENARIO)'
	molecule $(@:molecule-%=%) --scenario-name $(MOLECULE_SCENARIO)

molecule-destroy:
	@echo MOLECULE_SCENARIO='$(MOLECULE_SCENARIO)'
	molecule destroy --scenario-name $(MOLECULE_SCENARIO)

clean:
	rm -Rf .ansible/

help:
	$(info $(HELP))


#------------------------------------------------------------------------------
# Continuous integration
#------------------------------------------------------------------------------
lint-ansible:
	ansible-lint --force-color

lint-yaml:
	yamllint .

## lint: Run every lint-* check, secrets first
##  The fast ones, then the slow ones (see FAST_LINTS and SLOW_LINTS).
.PHONY: lint
lint: $(FAST_LINTS) $(SLOW_LINTS)

## lint-gitleaks: Scan the staged changes, then the history, for secrets
##  Listed first in lint: a leaked secret matters more than a style problem.
.PHONY: lint-gitleaks
lint-gitleaks:
	$(info $(SECTION))
	@echo ':: Scanning the staged changes for secrets'
	$(GITLEAKS_CMD) --staged --redact .
	@echo ':: Scanning the history for secrets'
	$(GITLEAKS_CMD) --redact $${GITLEAKS_LOG_OPTS:+--log-opts="$$GITLEAKS_LOG_OPTS"} .

## lint-gitleaks-unredacted: Same scans as lint-gitleaks, findings not redacted
##  Not run by lint: it prints secrets, and CI logs must never show one.
.PHONY: lint-gitleaks-unredacted
lint-gitleaks-unredacted:
	$(info $(SECTION))
	$(GITLEAKS_CMD) --staged .
	$(GITLEAKS_CMD) $${GITLEAKS_LOG_OPTS:+--log-opts="$$GITLEAKS_LOG_OPTS"} .

## lint-actionlint: Lint the GitHub Actions workflows
.PHONY: lint-actionlint
lint-actionlint:
	$(info $(SECTION))
	actionlint

## lint-nix: Check that the Nix files parse
.PHONY: lint-nix
lint-nix:
	$(info $(SECTION))
	nix-instantiate --parse $(NIX_FILES) > /dev/null

## lint-shellcheck: Lint the shell scripts
.PHONY: lint-shellcheck
lint-shellcheck:
	$(info $(SECTION))
	shellcheck --external-sources $(SHELL_SCRIPTS)

## lint-zizmor: Audit the GitHub Actions workflows for security problems
##  Offline: the online audits need a GitHub token.
.PHONY: lint-zizmor
lint-zizmor:
	$(info $(SECTION))
	zizmor --offline .github


#------------------------------------------------------------------------------
# Other
#------------------------------------------------------------------------------
define HELP
Please call with one of the following targets:

  $(sort $(all_phony_targets))

endef
