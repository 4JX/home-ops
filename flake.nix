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
        {
          config,
          pkgs,
          ...
        }:
        {
          devShells.default = pkgs.mkShell {
            packages =
              cliPackages pkgs ++ kubePackages pkgs ++ lintPackages pkgs ++ [ config.treefmt.build.wrapper ];
          };

          devShells.site =
            let
              quartz = pkgs.fetchzip {
                url = "https://codeload.github.com/jackyzha0/quartz/tar.gz/refs/tags/v5.5.0";
                extension = "tar.gz";
                hash = "sha256-LVMfNC1w8eNca90nHdqAl8hROam492uagFAs78IlMN0=";
              };
              tools = [
                pkgs.git
                pkgs.nodejs_24
              ];
            in
            pkgs.mkShell {
              packages = tools ++ [
                (pkgs.writeShellApplication {
                  name = "site";
                  runtimeInputs = tools;
                  text = ''
                    repo=$(git rev-parse --show-toplevel)
                    work=$(mktemp -d)
                    trap 'rm -rf "$work"' EXIT
                    cd "$work"
                    cp -R --no-preserve=mode ${quartz}/. .
                    cp "$repo/quartz.config.yaml" .
                    cp "$repo/quartz/styles/custom.scss" quartz/styles/
                    npm ci --prefer-offline --no-audit --no-fund
                    node quartz/bootstrap-cli.mjs plugin install
                    node quartz/bootstrap-cli.mjs build -d "$repo/docs/site" --serve "$@"
                  '';
                })
              ];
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
