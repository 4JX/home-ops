{
  description = "Home server";

  outputs =
    inputs@{
      parts,
      ...
    }:
    let
      cliPackages = pkgs: [
        pkgs.age
        pkgs.cloudflared
        pkgs.mise
        pkgs.sops
        pkgs.yq-go
      ];
      kubePackages = pkgs: [
        (pkgs.callPackage ./flate.nix { })
        pkgs.helmfile
        pkgs.k9s
        pkgs.kubectl
        pkgs.kubernetes-helm
        pkgs.sofka
      ];
      lintPackages = pkgs: [
        pkgs.actionlint
        pkgs.deadnix
        pkgs.kubeconform
        pkgs.nixfmt
        pkgs.pluto
        pkgs.statix
        pkgs.yamlfmt
        pkgs.zizmor
      ];
    in
    parts.lib.mkFlake { inherit inputs; } {
      imports = [
        ./fmt.nix
      ];

      systems = [ "x86_64-linux" ];

      perSystem =
        { config, pkgs, ... }:
        {
          devShells.default = pkgs.mkShell {
            packages =
              cliPackages pkgs ++ kubePackages pkgs ++ lintPackages pkgs ++ [ config.treefmt.build.wrapper ];
          };
        };

      flake = {
        nixosModules = {
          home-ops =
            { pkgs, ... }:
            {
              imports = [
                (import ./nix {
                  kubePackages = kubePackages inputs.nixpkgs.legacyPackages.${pkgs.stdenv.hostPlatform.system};
                })
              ];
            };
        };
      };
    };

  inputs = {
    nixpkgs.url = "github:nixos/nixpkgs/nixos-unstable";

    parts.url = "github:hercules-ci/flake-parts";

    treefmt-nix.url = "github:numtide/treefmt-nix";
  };
}
