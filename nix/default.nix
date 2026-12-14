{ kubePackages }:
{ lib, ... }:
{
  imports = [
    (import ./k3s.nix { inherit kubePackages; })
    ./vpn-client.nix
  ]
  # Application host requirements live beside their Kubernetes configuration
  ++ lib.fileset.toList (
    lib.fileset.fileFilter (file: lib.hasSuffix ".host.nix" file.name) ../kubernetes/apps
  );
}
