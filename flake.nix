{
  description = "Home server";

  outputs =
    inputs@{
      parts,
      ...
    }:
    parts.lib.mkFlake { inherit inputs; } {
      imports = [
        ./fmt.nix
      ];

      systems = [ "x86_64-linux" ];

      perSystem =
        { pkgs, ... }:
        {
          devShells.default = pkgs.mkShell {
            packages = [
              (pkgs.callPackage ./flate.nix { })
              pkgs.cloudflared
              pkgs.helmfile
              pkgs.kubectl
              pkgs.kubernetes-helm
              pkgs.mise
              pkgs.sops
              pkgs.yq-go
            ];
          };
        };

      flake = {
        nixosModules = {
          home-ops = ./nix;
        };
      };
    };

  inputs = {
    nixpkgs.url = "github:nixos/nixpkgs/nixos-unstable";

    parts.url = "github:hercules-ci/flake-parts";

    treefmt-nix.url = "github:numtide/treefmt-nix";
  };
}
