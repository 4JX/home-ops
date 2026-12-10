{ cliPackages }:
{
  imports = [
    (import ./k3s.nix { inherit cliPackages; })
  ];
}
