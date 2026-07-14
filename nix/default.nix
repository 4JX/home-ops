{ kubePackages }:
{ lib, ... }:
{
  imports = [
    (import ./k3s.nix { inherit kubePackages; })
  ]
  # Application host requirements live beside their Kubernetes configuration
  ++ lib.fileset.toList (
    lib.fileset.fileFilter (file: lib.hasSuffix ".host.nix" file.name) ../kubernetes/apps
  );
}
