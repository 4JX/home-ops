{
  description = "Home server";

  outputs =
    inputs@{
      parts,
      ...
    }:
    let
      cliPackages = pkgs: [
        (pkgs.callPackage ./flate.nix { })
        pkgs.age
        pkgs.cloudflared
        pkgs.helmfile
        pkgs.jq
        pkgs.k9s
        pkgs.kubectl
        pkgs.kubernetes-helm
        pkgs.mise
        pkgs.sops
        pkgs.yq-go
      ];
    in
    parts.lib.mkFlake { inherit inputs; } {
      imports = [
        ./fmt.nix
      ];

      systems = [ "x86_64-linux" ];

      perSystem =
        { pkgs, ... }:
        {
          devShells.default = pkgs.mkShell {
            packages = cliPackages pkgs;
          };
        };

      flake = {
        nixosModules = {
          home-ops = import ./nix { inherit cliPackages; };
        };
      };
    };

  inputs = {
    nixpkgs.url = "github:nixos/nixpkgs/nixos-unstable";

    parts.url = "github:hercules-ci/flake-parts";

    treefmt-nix.url = "github:numtide/treefmt-nix";
  };
}
