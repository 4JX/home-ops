{
  disko,
  nixpkgs,
  kubePackages,
}:
let
  inherit (nixpkgs) lib;
  hosts = lib.filterAttrs (
    name: type: type == "directory" && builtins.pathExists (./hosts + "/${name}/default.nix")
  ) (builtins.readDir ./hosts);

  # Host requirements from Kubernetes related workloads
  appModules = lib.fileset.toList (
    lib.fileset.fileFilter (file: lib.hasSuffix ".host.nix" file.name) ../kubernetes/apps
  );
in
{
  bootstrap-vpn-client = ./bootstrap-vpn-client.nix;

  hosts = lib.mapAttrs (
    name: _:
    { pkgs, ... }:
    {
      imports = [
        disko.nixosModules.disko
        ./storage.nix
        (import ./k3s.nix {
          kubePackages = kubePackages nixpkgs.legacyPackages.${pkgs.stdenv.hostPlatform.system};
        })
        (./hosts + "/${name}")
      ]
      ++ appModules;
    }
  ) hosts;
}
