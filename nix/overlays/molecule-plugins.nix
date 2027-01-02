# Overlay: molecule-plugins 26.11.0, ahead of nixpkgs.
#
# nixpkgs nixos-26.11 ships molecule-plugins 25.8.12.  Upstream released
# 26.11.0 on 2026-11-02, after about 11 months with no release.  The
# package has no maintainer in nixpkgs, so updates are slow.
#
# Remove this file, and its line in flake.nix, once the locked nixpkgs has
# molecule-plugins 26.11.0 or newer.  Tracked in docs/follow-ups.md.
#
# nixpkgs:
#   - Open update PR (r-ryantm bot):
#     https://github.com/NixOS/nixpkgs/pull/540003
#   - Last update, 23.5.3 to 25.8.12 (merged):
#     https://github.com/NixOS/nixpkgs/pull/527166
#   - Its update request (closed):
#     https://github.com/NixOS/nixpkgs/issues/469255
#   - Maintainer dropped (merged):
#     https://github.com/NixOS/nixpkgs/pull/469309
# Upstream release:
#   https://github.com/ansible-community/molecule-plugins/releases/tag/v26.11.0
#
# The hash is not bumped by Renovate.  To update: set the version, set
# `hash = lib.fakeHash`, run `nix develop`, and copy the `got:` hash.
final: prev: {
  pythonPackagesExtensions = prev.pythonPackagesExtensions ++ [
    (pyFinal: pyPrev: {
      molecule-plugins = pyPrev.molecule-plugins.overridePythonAttrs (old: rec {
        version = "26.11.0";
        src = prev.fetchFromGitHub {
          owner = "ansible-community";
          repo = "molecule-plugins";
          tag = "v${version}";
          hash = "sha256-VT1ga0Cd6A0vom1DB42iWYygj+FRS7OAptIGsYytKbY=";
        };
      });
    })
  ];
}
