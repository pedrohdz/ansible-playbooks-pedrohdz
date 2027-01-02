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

simple_molecule_targets := \
	molecule-converge \
	molecule-test

all_phony_targets := \
	$(simple_molecule_targets) \
	ci \
	clean \
	lint \
	lint-ansible \
	lint-yaml \
	molecule-destroy \
	pre-commit \
	update-requirements

.PHONY: $(all_phony_targets)


#------------------------------------------------------------------------------
# Targets
#------------------------------------------------------------------------------
all: pre-commit

pre-commit: lint

# Everything CI runs: lint first, then the Molecule tests.
ci: lint .WAIT molecule-test

$(simple_molecule_targets):
	@echo MOLECULE_SCENARIO='$(MOLECULE_SCENARIO)'
	bash -c 'set -e; \
		source .venv/bin/activate; \
		molecule $(@:molecule-%=%) --scenario-name $(MOLECULE_SCENARIO)'

molecule-destroy:
	@echo MOLECULE_SCENARIO='$(MOLECULE_SCENARIO)'
	bash -c 'set -e; \
		source .venv/bin/activate || exit 0; \
		molecule destroy --scenario-name $(MOLECULE_SCENARIO)'

clean:
	rm -Rf .venv/ .ansible/

update-requirements: | clean _update-requirements clean

_update-requirements:
	python3 -m venv .venv
	.venv/bin/pip install --upgrade --upgrade-strategy eager wheel setuptools pip
	.venv/bin/pip install \
			ansible \
			ansible-lint \
			certifi \
			molecule \
			'molecule-plugins[podman]'
	.venv/bin/pip freeze > requirements.txt

help:
	$(info $(HELP))


#------------------------------------------------------------------------------
# Continuous integration
#------------------------------------------------------------------------------
lint-ansible:
	ansible-lint --force-color

lint-yaml:
	yamllint .

lint: lint-ansible lint-yaml


#------------------------------------------------------------------------------
# Other
#------------------------------------------------------------------------------
define HELP
Please call with one of the following targets:

  $(sort $(all_phony_targets))

endef
