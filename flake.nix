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
      # Overrides of nixpkgs packages, one file each.
      overlays = [
        (import ./nix/overlays/molecule-plugins.nix)
      ];
      forAllSystems = f: nixpkgs.lib.genAttrs systems
        (system: f (import nixpkgs { inherit system overlays; }));
    in
    {
      devShells = forAllSystems (pkgs: {
        default = pkgs.mkShellNoCC {
          packages = with pkgs; [
            gnumake
            python314

            # Ansible and Molecule.  One Python environment, so Molecule
            # finds the podman driver from molecule-plugins.  `ansible` is
            # the full package: the collections the driver needs
            # (containers.podman, ansible.posix) come with it.  podman
            # itself comes from the host.
            (python3.withPackages (ps: [
              ps.ansible
              ps.molecule
              ps.molecule-plugins
            ]))
            ansible-lint
            yamllint

            # Secret scanning: make lint-gitleaks
            gitleaks

            # GitHub Actions: make lint-actionlint, make lint-zizmor
            actionlint
            zizmor
          ];

          # The Makefile refuses to run without this.
          shellHook = ''
            export ANSIBLE_PLAYBOOKS_PEDROHDZ_SHELL=flake
          '';
        };
      });
    };
}
