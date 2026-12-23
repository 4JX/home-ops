{ config, lib, ... }:
{
  networking.hostId = "f67c6edf";
  disko = lib.mkIf config.local.home-ops.disko.enable (import ./disko.nix).disko;
}
