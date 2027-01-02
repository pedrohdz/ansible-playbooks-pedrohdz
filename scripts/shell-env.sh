# shellcheck shell=bash
#
# Sourced from flake.nix's shellHook.  Registers the git pre-commit hook.
# No strict mode here: it would leak into the interactive shell.

if [[ "${BASH_SOURCE[0]}" == "${0}" ]]; then
  echo "ERROR - $0: must be sourced, not executed" >&2
  exit 1
fi


#------------------------------------------------------------------------------
# Functions
#------------------------------------------------------------------------------
# _shell_env_log <level> <text>: INFO is a progress message, marked with
# `:: `; any other level is the prefix of an error or warning.
_shell_env_log() {
  if [[ "$1" == 'INFO' ]]; then
    echo ":: shell-env: $2" >&2
  else
    echo "$1 - shell-env: $2" >&2
  fi
}

# _shell_env_git_at_least <major.minor>: true when git is at least that.
_shell_env_git_at_least() {
  local _have

  _have=$(git --version 2> /dev/null \
    | sed -E -n 's/^git version ([0-9]+\.[0-9]+).*/\1/p')
  [[ -n "$_have" ]] \
    && [[ "$(printf '%s\n%s\n' "$1" "$_have" | sort -V | head -n 1)" == "$1" ]]
}

# _shell_env_git_hook <root>: registers the fast lints as a repo-local,
# config-based git hook (git >= 2.54).  It coexists with any other hooks and
# does not need core.hooksPath.  The hook starts its own dev shell, so a commit
# from any terminal or editor runs the same tools.  It does nothing in a
# worktree without a flake.nix, such as one on an older branch: the config is
# shared by every worktree.  A config that cannot be written is a warning: a
# read-only .git/config must not stop the shell.
_shell_env_git_hook() {
  # The friendly name must not be an event name, so not `pre-commit`.
  local _name='hook.fast-lints'
  local _event='pre-commit'
  local _command="[ -f flake.nix ] || exit 0; exec nix develop --command make -j pre-commit"

  # An older git writes the keys and never runs the hook.
  if ! _shell_env_git_at_least 2.54; then
    _shell_env_log WARN 'git is older than 2.54; pre-commit hook not installed'
    return 0
  fi

  if [[ "$(git -C "$1" config --local --get "$_name.event" 2> /dev/null)" == "$_event" ]] \
    && [[ "$(git -C "$1" config --local --get "$_name.command" 2> /dev/null)" == "$_command" ]]; then
    return 0
  fi

  if git -C "$1" config --local --replace-all "$_name.event" "$_event" \
    && git -C "$1" config --local --replace-all "$_name.command" "$_command"; then
    _shell_env_log INFO 'installed the git pre-commit hook: make -j pre-commit'
  else
    _shell_env_log WARN 'cannot write the git config; pre-commit hook not installed'
  fi
}


#------------------------------------------------------------------------------
# Main
#------------------------------------------------------------------------------
# A CI runner never commits, so there is nothing to register.
if [[ -z "${CI:-}" ]]; then
  # The checkout the shell was started in.  The script itself is a copy in
  # the Nix store, so its own path says nothing about the checkout.
  _shell_env_root=$(git rev-parse --show-toplevel 2> /dev/null)

  if [[ -n "$_shell_env_root" && -f "$_shell_env_root/flake.nix" ]]; then
    _shell_env_git_hook "$_shell_env_root"
  else
    _shell_env_log WARN 'not in a checkout of this repo; pre-commit hook not installed'
  fi
fi

unset _shell_env_root
unset -f _shell_env_log _shell_env_git_at_least _shell_env_git_hook

# vim: filetype=bash
