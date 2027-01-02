# Dev shell for this repo: `nix develop`, then `make help`.  To get a
# shell of your own choosing: `nix develop --command zsh`.  In CI,
# `nix develop --command make ...`.
{
  description = "ansible-playbooks-pedrohdz dev shell";

  inputs.nixpkgs.url = "github:NixOS/nixpkgs/nixos-26.11";

  outputs = { self, nixpkgs }:
    let
      systems = [
        "aarch64-darwin"
        "aarch64-linux"
        "x86_64-darwin"
        "x86_64-linux"
      ];
      forAllSystems = f: nixpkgs.lib.genAttrs systems
        (system: f nixpkgs.legacyPackages.${system});
    in
    {
      devShells = forAllSystems (pkgs: {
        default = pkgs.mkShellNoCC {
          packages = with pkgs; [
            gnumake
            python314
          ];

          # The Makefile refuses to run without this.
          shellHook = ''
            export ANSIBLE_PLAYBOOKS_PEDROHDZ_SHELL=flake
          '';
        };
      });
    };
}
